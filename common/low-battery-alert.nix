/*
  notes,
    script is named low-battery-alert, but service is low-battery-alert
    journalctl -u low-battery-alert
    journalctl -u low-battery-alert -f

    systemctl status low-battery-alert
    systemctl restart low-battery-alert

    systemctl cat low-battery-alert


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


  # use ../ to cd up out of common
  config.environment.etc."low-battery-alert".source =  ../resources/low-battery-alert ;

  config.environment.etc."test.wav".source          =  ../resources/test.wav;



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
      # Environment="XDG_RUNTIME_DIR=/run/user/1000";
      # echo $XDG_RUNTIME_DIR
      Environment="XDG_RUNTIME_DIR=/run/user/1001";

      ExecStart = ''
        ${shell} /etc/low-battery-alert
        '';
    };
 };

}


/*
  old,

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

