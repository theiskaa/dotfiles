#!/bin/sh
# Battery icon and level for the status bar; prints nothing on a desktop.
info=$(pmset -g batt | grep -o '[0-9]*%; [a-z ]*')
[ -z "$info" ] && exit 0
level=${info%%%*}
case $info in
*discharging*) ;;
*charg* | *charged* | *finishing*) printf '#[fg=green]\357\203\247  #[fg=white]%s%%' "$level"; exit 0 ;;
esac
if [ "$level" -le 20 ]; then color=red; icon='\357\211\204'
elif [ "$level" -le 40 ]; then color=yellow; icon='\357\211\203'
elif [ "$level" -le 60 ]; then color=brightblack; icon='\357\211\202'
elif [ "$level" -le 85 ]; then color=brightblack; icon='\357\211\201'
else color=brightblack; icon='\357\211\200'
fi
printf "#[fg=$color]$icon  #[fg=white]%s%%" "$level"
