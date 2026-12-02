# Coder runs agent workspaces

Self-hosted Coder supplies the workspace lifecycle (create, stop, delete, agent, SSH), so there is no custom controller. It has its own Postgres, logs in through Dex with signups off and keeps a `+breakglass` password owner for when OIDC breaks. Workspaces run without root. The template is Coder state that ArgoCD can't apply, so a hook Job in homekube-apps pushes it after each change, as a Template Admin user (service accounts need a licence), and only when it differs from the active version, since every push creates one ([#81](https://github.com/jangroth/homekube/issues/81)).

Replaces [Decision 081](../archive/decisions/DECISIONS.md).
