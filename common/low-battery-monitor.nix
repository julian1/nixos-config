/*
  notes,
    script is named low-battery-check, but service is low-battery-alert
    journalctl -u low-battery-alert
    systemctl status low-battery-alert
    journalctl -u low-battery-alert -f



*/
{ lib,  pkgs, config, ... }:

with lib;

let

  # environment.etc.

 shell = "${pkgs.bash}/bin/bash";

in
{


  # IMPORTANT
  # deploy to /etc/   to easily see, modify, or call manually.

  # issue with BAT. that may be BAT0 or BAT1.

  # we may want to deploy this file from /nixos-config/resources
  # just ./local
  # we are creating a lot of confusion, with the re-direction to /root

  config.environment.etc."low-battery-check" =  {

    mode = "0777";
    text = ''

      # looping version. without systemd timer which is too chatty in the logs

      beep() {

        # echo "in beep()"
        # whoami
        /run/current-system/sw/bin/pw-play  /home/me/test.wav || echo 'Unable to play sound'
      }

      run() {
        # Note. capacity may not be 100%. eg. 97. espically if allow to run down/ then recharge.
        # this may conflict with need to keep threshold below capacity
        # threshold=50
        threshold=95

        capacity=$(cat /sys/class/power_supply/BAT?/capacity)
        status=$(cat /sys/class/power_supply/BAT?/status)

        # uncomment, for log progress
        # journalctl -f -u low-battery-alert
        echo "$(date) xxx whoami=$(whoami), status=$status, threshold=$threshold, capacity=$capacity"

        # beep if below threshold and not charging
        # status can be "Not charging"  "Charging" Discharging
        # if [[ "$capacity" -le "$threshold"  && ! ( "$status" == "Charging" || "$status" == "Not charging" ) ]] ; then
        if [[ "$capacity" -le "$threshold"  &&  "$status" == "Discharging"  ]] ; then

          # we are discharging and below threshold capacity
          # log this state only
          echo "$(date) xxx whoami=$(whoami), status=$status, threshold=$threshold, capacity=$capacity"
          echo "should beep"
          beep
        else
          # echo "no beep"
          true
        fi
      }


      while true; do
        run
        sleep 60
      done

    '';
  };



  config.systemd.services.low-battery-alert = {

    wantedBy = [ "multi-user.target" ];

    # wants = [ "pipewire.service" ];
    after = [ "sound.target" "network.target" ];

    description = "Send alerts on low battery";

    serviceConfig = {
      Type = "simple";
      # IMPORTANT - user must be valid!!!
      User = "me";

      # Set necessary environment variables for PulseAudio/PipeWire access
      Environment="XDG_RUNTIME_DIR=/run/user/1000";

      ExecStart = ''
        ${shell} /etc/low-battery-check

        '';
    };
 };

}


/*

  # wave_file = "${pkgs.speech-dispatcher}/share/sounds/speech-dispatcher/test.wav";
  speaker-test = "${pkgs.alsa-utils}/bin/speaker-test";

   beep_old() {
     #https://unix.stackexchange.com/questions/1974/how-do-i-make-my-pc-speaker-beep
     #speaker-test -t sine -f 1000 -l 1 & sleep .5 && kill -9 $! > /dev/null 2>&1

     # required in nixos. else cannot find.  note. user 1000 is user me.
     export PULSE_SERVER=unix:/run/user/1000/pulse/native;

     ${speaker-test} -t sine -f 1000 -l 1 > /dev/null & sleep .5 && kill -9 $!
   }
*/

