#!/usr/bin/env bash

VIDEO_DEVICE=""
MPV_PID=""
DISPLAY_CONNECTED=0

check_display() {
    # X11 users
    if command -v xrandr >/dev/null 2>&1; then
        if xrandr | grep -q " connected "; then
            DISPLAY_CONNECTED=1
        else
            DISPLAY_CONNECTED=0
        fi
    fi

    # Wayland users
    if command -v wlr-randr >/dev/null 2>&1; then
        if wlr-randr | grep -q " connected"; then
            DISPLAY_CONNECTED=1
        else
            DISPLAY_CONNECTED=0
        fi
    fi
}

find_webcam() {
    for dev in /dev/video*; do
        if [ -e "$dev" ]; then
            VIDEO_DEVICE="$dev"
            return
        fi
    done
    VIDEO_DEVICE=""
}

start_mpv() {
    if [ -n "$VIDEO_DEVICE" ] && [ "$DISPLAY_CONNECTED" = "1" ] && [ -z "$MPV_PID" ]; then
        echo "Starting mpv on $VIDEO_DEVICE"
        mpv --no-terminal \
            --fs \
            --hwdec=auto \
            --profile=low-latency \
            "av://v4l2:$VIDEO_DEVICE" &
        MPV_PID=$!
    fi
}

stop_mpv() {
    if [ -n "$MPV_PID" ]; then
        kill "$MPV_PID" 2>/dev/null
        MPV_PID=""
        echo "Stopped mpv."
    fi
}

# Main loop
while true; do
    check_display
    find_webcam

    if [ -z "$VIDEO_DEVICE" ] || [ "$DISPLAY_CONNECTED" = "0" ]; then
        stop_mpv
    else
        start_mpv
    fi

    sleep 1
done
