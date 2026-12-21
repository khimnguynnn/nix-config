{ pkgs, ... }:

{
  # Health break reminder: every 30 minutes from 09:00 to 17:00.
  # Notifications are rendered by Caelestia (the single notification owner).
  systemd.user.services.break-reminder = {
    Unit.Description = "Health Break Reminder";

    Service = {
      Type = "oneshot";
      ExecStart = ''
        ${pkgs.libnotify}/bin/notify-send \
          --urgency=critical \
          --app-name="Health Reminder" \
          --icon=appointment-soon \
          "Time to move! 🚶" \
          "Stand up, walk around and stretch for 5 minutes."
      '';
    };
  };

  systemd.user.timers.break-reminder = {
    Unit.Description = "30-minute Health Break Timer";

    Timer = {
      # 09:00, 09:30, ... 16:30, then 17:00.
      OnCalendar = [
        "*-*-* 09..16:00,30:00"
        "*-*-* 17:00:00"
      ];
      AccuracySec = "1s";
      Persistent = false;
      Unit = "break-reminder.service";
    };

    Install.WantedBy = [ "timers.target" ];
  };
}
