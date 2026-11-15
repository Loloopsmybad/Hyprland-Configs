#!/bin/bash
if pgrep -x gammastep > /dev/null; then
    pkill gammastep
else
    gammastep -t 5500:5500 &
fi
