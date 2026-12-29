# Kubescape Lab: scan, fix, rescan

**Warning:** `insecure/app.yaml` is privileged and mounts the node's filesystem. Run it only on this throwaway kind cluster.

## Requirements
Docker, kind, kubectl, make and Kubescape:

    curl -s https://raw.githubusercontent.com/kubescape/kubescape/master/install.sh | /bin/bash

## Steps
| Command | What it does |
|---|---|
| `make up` | Creates the kind cluster |
| `make deploy` | Deploys the insecure app |
| `make scan` | Scans and saves `reports/before.json` |
| `make fix` | Applies the hardened manifest |
| `make rescan` | Scans and saves `reports/after.json` |
| `make gate` | CI-style check of the manifests (`THRESHOLD=80`) |
| `make clean` | Deletes the cluster and reports |

## What gets fixed
| Problem | Fix |
|---|---|
| Privileged, root | Non-root UID 101, not privileged |
| Privilege escalation, capabilities | Disabled, all dropped |
| Host `/` mounted | Removed; only an `emptyDir` for `/tmp` |
| Writable root filesystem | Read-only |
| No limits or probes | Added |
| Password in plain env | Removed |
| API token mounted | Disabled |
| `latest` image | Version tag, unprivileged nginx |
| Open network | NetworkPolicy: ingress on 8080 only, no egress |

## Notes
- Compare the two runs control by control. The score will not necessarily reach 100%, because some controls check the cluster itself (kind defaults) rather than your app.
- If `make gate` fails, read the failed controls before lowering the threshold.
