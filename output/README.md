<div align="center">

# flux

**The command-line interface for Flux CD, GitOps for Kubernetes.**

![GitHub Release](https://img.shields.io/github/v/release/fluxcd/flux2?display_name=tag)
![GitHub License](https://img.shields.io/github/license/fluxcd/flux2)

</div>

## About

Flux is a CNCF graduated project that keeps Kubernetes clusters in sync with
configuration stored in Git repositories, OCI artifacts and Helm repositories,
and automates updates when there is new code to deploy.

The `flux` CLI bootstraps Flux onto a cluster (`flux bootstrap github`,
`gitlab`, `gitea`, `bitbucket-server` or plain `git`), committing its own
manifests to the repository it then reconciles from. Afterwards it creates
and inspects sources, Kustomizations, Helm releases, image automation and
alerts, and reconciles, suspends, resumes, diffs or traces them on demand.

flux reaches the cluster through your kubeconfig (`~/.kube/config` or
`$KUBECONFIG`), the same way kubectl does; kubectl itself is not required.
Run `flux check --pre` to see whether a cluster is ready for Flux.

Bash, zsh and fish completions are included.

**[Read the documentation](https://fluxcd.io/flux/)**
