# server

`bree` is a single bare-metal NixOS host running k3s. Nix builds the host and
bootstraps the cluster. Flux takes over from there, and reconciles everything
under [`kubernetes/`](../../kubernetes) from this repo.

| Layer        | Owned by                       | Lives in                  |
| ------------ | ------------------------------ | ------------------------- |
| Host, disks  | NixOS, disko, impermanence     | `modules/hosts/bree/`     |
| k3s          | NixOS module                   | `modules/server/k3s.nix`  |
| Flux         | bootstrapped by Nix            | `kubernetes/flux-system/` |
| Applications | Flux                           | `kubernetes/apps/`        |
| Secrets      | private flake / encrypted repo | `nix-secrets`             |

## Threat model

This repo is public. The threat model is written down first so that later
decisions (network policy, secret handling, exposure) can point back to it.

### Assets

What would hurt to lose, leak or have tampered with:

| Asset                                                        | Lose | Leak | Tamper |
| ------------------------------------------------------------ | :--: | :--: | :----: |
| Media library on the HDD (~6 TB)                             | med  | low  |  low   |
| App state (configs, databases)                               | med  | low  |  med   |
| Credentials (VPN, indexers, SSO)                             | low  | high |  high  |
| The host as a compute/network foothold                       |  -   |  -   |  high  |
| Link between my IP and this stack (domain, services, config) |  -   | med  |   -    |
| Link between my IP and torrent activity                      |  -   | high |   -    |
| Home network connectivity (ISP relations)                    | high |  -   |   -    |

### Entry points

1. **HTTPS ingress** (443, port-forwarded): reverse proxy, SSO in front of most
   apps, most apps also restricted to LAN.
2. **BitTorrent** peers (port-forwarded): public client exposed for greater
   connectivity.
3. **SSH** (LAN only): key auth, root via key for deploys.
4. **Git**: Flux pulls this repo. Anyone who can merge to the tracked branch can
   run arbitrary workloads on the cluster.
5. **Upstream images and charts**: every container is third-party code.
6. **Downloaded media**: every artefact downloaded during application runtime.
7. **This README and the rest of the repo**: reconnaissance for anyone reading.

### Adversaries

1. Opportunistic network-level scanners
   - Who: automated bots/script kiddies scanning the IPv4 space for open ports
   - Entry point(s): 1, 2
   - Threat: Tamper
   - Mitigation:
     1. Prevention: Expose limited ports
        1. 443 for application traffic
        2. 51414 for the public BitTorrent client
     2. Detection: External monitoring such as Shodan Monitor for port drift
     3. Detection: Alerting on sudden increase in traffic or resource use
2. Opportunistic application-level scanners
   - Who: automated bots who know a domain, testing common routes trying to find
     secrets (example.com/.env)
   - Entry point(s): 1
   - Threat: Leak, Tamper
   - Mitigation:
     1. Prevention: Wildcard cert to avoid publishing subdomains in logs
     2. Prevention: Firewall GeoIP allow-listing
     3. Prevention: Fail2Ban/CrowdSec banning known or likely culprits
     4. Prevention: Apps are only reachable over a public ingress when necessary
        for their function.
     5. Prevention: Admin interfaces are ONLY reachable over the LAN, never
        through a public ingress.
     6. Detection: Alerting on successful SSO login from a new country or IP
     7. Detection: Alerting on bursts of new login attempts
3. Vulnerable application image
   - Who: honest code with a vulnerability/bug that can be compromised by the
     external parties documented in the threats above. Torrent files are
     included in these external parties.
   - Entry point(s): 1, 2, 6
   - Threat: Leak, Tamper
   - Mitigation:
     1. Prevention: Fast automated updates for CVE patches
     2. Detection: CVE scanning and alerting of new, related findings
4. Malicious application image
   - Who: compromised image source leading to malicious code being run. Likely
     from a supply chain attack. Vulnerability starts within the cluster
   - Entry point(s): 5
   - Threat: Leak, Tamper
   - Mitigation:
     1. Prevention: Strict release cooldown period for non-CVE patches
     2. Prevention: Well-recognised images and image repos
     3. Prevention: Immutable image references
     4. Containment: Network segregation
     5. Containment: Principle of least privilege, e.g. RO file system, no
        installs
     6. Detection: CVE scanning and alerting of new, related findings
     7. Detection: Alert on new failed network connection
5. Untrusted content being downloaded
   - Who: torrents uploaded by bad actors which contain malicious content
   - Entry point(s): 6
   - Threat: Leak, Tamper
   - Mitigation:
     1. Containment: Mount media as read-only when possible
     2. Containment: Ensure extra care is taken with 4.4 and 4.5 with any pod
        touching said media
     3. Prevention: Ensure extra care is taken with 3.1 with any pod touching
        said media
     4. Detection: Alert on new failed network connection
6. Digital rights holder
   - Who: digital rights holders monitoring torrents and issuing cease and
     desist with threat of ISP takedowns
   - Entry point(s): 2
   - Threat: Leak, Lose
   - Mitigation:
     1. Prevention: VPN kill switch and network policy blocking torrent traffic
        from my ISP
        1. Carve-out: A public torrent client will run exposing its ports; only
           limited, non-automated torrents will use this client.
     2. Prevention: Premium VPN provider with public security reports and
        zero-log policies
     3. Detection: Sidecar within the torrent client pod checking the public IP
        is not my home IP on a schedule
7. Repository write access compromise
   - Who: anyone with push/write access to the branch Flux monitors
   - Entry point(s): 4
   - Threat: Tamper
   - Mitigation:
     1. Prevention: Strong password and 2FA on GitHub account
     2. Prevention: Least-privilege workflows and actions pinned by SHA, updated
        with review by Renovate.
     3. Planned: Flux applies with scoped service accounts, not cluster-admin.
     4. Planned: Flux verifies commit signatures.
     5. Detection: GitHub alerts for new sign-ins, tokens and SSH keys
     6. Detection: Flux notification on changes
8. Targeted attacker using public repo
   - Who: anyone with read access to this repo, so everyone
   - Entry point(s): 7
   - Threat: Leak (enables 1–3 via design knowledge)
   - Mitigation:
     1. Prevention: No system identifiers are added to the repo. Broad config is
        visible; IPs, domains and allow-lists are private.

### Trust boundaries

1. Internet → ingress controller
2. Ingress → SSO → app
3. Pod → pod (same node, shared kernel)
4. Pod → host (hostPath mounts of the media disk)
5. GitHub → Flux → cluster API
6. Public repo → private secrets
7. Cluster → Discord (alert contents leave the system)

### Alerting

Every Detection entry above ends in one of these destinations:

| Destination      | For                                                    | Examples                                 |
| ---------------- | ------------------------------------------------------ | ---------------------------------------- |
| Discord: alerts  | Something needs action                                 | VPN leak, new SSO login location         |
| Discord: changes | Routine, expected activity worth a glance              | Flux applied a commit, new CVE report    |
| Email            | Sources that can only email, and the dead man's switch | GitHub security alerts, heartbeat missed |

- Every message in the alerts channel needs an action. If it can be ignored, it
  belongs in changes or nowhere. Each one links to a runbook.
- Alerts are grouped and rate-limited, so a flood (accidental or deliberate)
  can't bury the one that matters.
- Discord is reached through a webhook. The URL is a secret: anyone holding it
  can post fake or flooding messages.
- Alert contents leave the system (trust boundary 7), so they never include
  secrets or credentials.
- Silence must not mean "healthy". A heartbeat is sent on a schedule to an
  external dead man's switch, which alerts by email if bree or the alert
  pipeline goes quiet. It uses a different path from Discord so that losing the
  webhook can't also silence the alert about it.

### Out of scope

- Physical access to the machine.
- A compromised workstation holding my SSH keys.
- Hardware failure and backups; covered separately.

### Accepted risks

| Risk                                                                       | Why accepted                                                                                                     | Compensating control                                       | Revisit when                                                          |
| -------------------------------------------------------------------------- | ---------------------------------------------------------------------------------------------------------------- | ---------------------------------------------------------- | --------------------------------------------------------------------- |
| Flux applies any commit on the tracked branch, as cluster-admin (7.3, 7.4) | Getting a working cluster first; both add friction while the layout is still changing                            | I'm actively developing and review every change that lands | Before leaving the cluster unattended, or enabling Renovate automerge |
| Targeted attackers using information here for guided attacks (8)           | The design is public by choice (Kerckhoffs). Security assumes an attacker knows both the design and its location | Identifying values are secret for reduced exposure         | I see evidence of a targeted attacker                                 |

### What stays out of this repo

Anything that identifies the deployment rather than describes it: domain names,
public IPs, allow-listed addresses, usernames, VPN endpoints. These go in the
secrets repo and are injected at build or reconcile time.

Secrets themselves are never committed here, not even encrypted.
