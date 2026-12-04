{pkgs, ...}: {
  # Cydonia host-specific k8s configuration (work environment)
  # Base k8s config (including krewfile plugins) is in shared/k8s.nix

  programs = {
    sofka = {
      enable = true;
      skin.name = "dracula";
      settings = {
        journal = {
          enabled = true;
          max_size_mb = 64;
        };
        # Surface the custom "designation" node label as a role, so nodes
        # labelled designation=sharedxl show "sharedxl" in the ROLES column.
        node_roles.label_keys = ["designation"];
        # Extra node columns for blue/green node pools. Paths are JSON
        # Pointers, so "/" inside a label key is escaped as "~1".
        views.nodes.columns = [
          {
            name = "COLOR";
            path = "/metadata/labels/cloud.hivemq.com~1nodepool-color";
          }
          {
            name = "POOL-DESIGNATION";
            path = "/metadata/labels/cloud.hivemq.com~1nodepool-designation";
          }
          {
            name = "DESIGNATION";
            path = "/metadata/labels/designation";
          }
          {
            name = "RETIRING";
            path = "/metadata/labels/cloud.hivemq.com~1nodepool-retiring";
          }
        ];
      };
    };

    k9s = {
      hotKeys = {
        # ArgoCD-specific hotkey for work environment
        shift-0 = {
          shortCut = "Shift-0";
          description = "ArgoCD Applications (argocd namespace)";
          command = "applications.argoproj.io argocd";
        };
      };
      plugins = {
        # ArgoCD-specific plugins for work environment
        enable-auto-sync = {
          shortCut = "s";
          confirm = true;
          scopes = [
            "applications.argoproj.io"
          ];
          description = "Enable ArgoCD auto-sync";
          command = "kubectl";
          background = false;
          args = [
            "--context=$CLUSTER"
            "--namespace=$NAMESPACE"
            "patch"
            "applications"
            "$NAME"
            "--type=json"
            "--patch=[{\"op\":\"replace\", \"path\": \"/spec/syncPolicy\", \"value\": {\"automated\": {} }}]"
          ];
        };
        disable-auto-sync = {
          shortCut = "Shift-S";
          confirm = true;
          scopes = [
            "applications.argoproj.io"
          ];
          description = "Disable ArgoCD auto-sync";
          command = "kubectl";
          background = false;
          args = [
            "--context=$CLUSTER"
            "--namespace=$NAMESPACE"
            "patch"
            "applications"
            "$NAME"
            "--type=json"
            "--patch=[{\"op\":\"replace\", \"path\": \"/spec/syncPolicy\", \"value\": {} }]"
          ];
        };
        ephemeral-container = {
          shortCut = "Shift-E";
          confirm = false;
          scopes = [
            "pods"
          ];
          description = "Run ephemeral container on a pod";
          command = "kubectl";
          background = false;
          args = [
            "--context=$CLUSTER"
            "--namespace=$NAMESPACE"
            "debug"
            "$NAME"
            "--tty"
            "--stdin"
            "--image=nicolaka/netshoot"
            "--profile=general"
          ];
        };
      };
    };
  };
  home.packages = with pkgs; [
    argocd
  ];
}
