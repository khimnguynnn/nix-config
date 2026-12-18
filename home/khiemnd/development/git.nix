{
  config,
  pkgs,
  lib,
  ...
}:

{
  programs.git = {
    enable = true;
    lfs.enable = true;
    # gitFull ships git-credential-libsecret, which `credential.helper =
    # "libsecret"` invokes; plain `pkgs.git` does not.
    package = pkgs.gitFull;

    # Global gitignore (~/.config/git/ignore), applied to every repo.
    # .omc/ is oh-my-claudecode's per-repo state, never committed.
    ignores = [ ".omc/" ];

    # Per-directory identity: any repo under ~/namitech/ uses the work email,
    # rendered by sops (modules/security/sops.nix) so it never enters this
    # public repo. Everything else keeps the personal identity in `settings`.
    includes = [
      {
        condition = "gitdir:~/namitech/";
        path = "/run/secrets/rendered/git-work.conf";
      }
    ];

    settings = {
      # Personal identity (GitHub: khimnguynnn). The ID+login noreply form is
      # what GitHub needs to attribute commits to that account. Repos under
      # ~/namitech/ override this with the work identity via the includeIf below.
      user.name = "Khiem Nguyen Dinh";
      user.email = "121276941+khimnguynnn@users.noreply.github.com";

      init.defaultBranch = "main";
      pull.rebase = true;
      push.autoSetupRemote = true;
      rebase.autoStash = true;
      fetch.prune = true;
      diff.colorMoved = "zebra";
      credential.helper = "libsecret";

      alias = {
        st = "status -sb";
        co = "checkout";
        br = "branch";
        lg = "log --graph --abbrev-commit --decorate --format=format:'%C(bold blue)%h%C(reset) - %C(bold green)(%ar)%C(reset) %C(white)%s%C(reset) %C(dim white)- %an%C(reset)%C(auto)%d%C(reset)' --all";
        undo = "reset --soft HEAD~1";
        cleanup = "!git branch --merged | rg -v 'main|master' | xargs -r git branch -d";
      };
    };
  };

  # delta: syntax-highlighted git diffs/pager with navigation.
  programs.delta = {
    enable = true;
    enableGitIntegration = true;
    options = {
      navigate = true; # n / N jump between files in a diff
      line-numbers = true;
      hyperlinks = true; # clickable file paths (ghostty supports it)
    };
  };

  programs.lazygit.enable = true;
  programs.gh = {
    enable = true;
    settings.git_protocol = "ssh";
  };

  # Secret storage for git/gh credentials: gnome-keyring is enabled system-wide.
  home.packages = with pkgs; [
    libsecret
    git-lfs
  ];
}
