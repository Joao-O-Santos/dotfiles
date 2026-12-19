#!/usr/bin/env bash
# Usage: record.sh [--no-audio] output.mp4
# Stop recording with Ctrl+C. Requires wf-recorder and ffmpeg.
set -o pipefail

if [[ ${1:-} == --no-audio ]]; then
    audio=false
    shift
else
    audio=true
fi

if [[ $# != 1 ]]; then
    echo 'Usage: record.sh [--no-audio] output.mp4' >&2
    exit 2
fi

if [[ $audio == true ]]; then
    wf-recorder -o DP-1 -r 60 -c rawvideo -x yuv420p -m nut -f /dev/stdout |
        ffmpeg -f nut -i pipe:0 \
            -f alsa -i default:2 \
            -c:a aac -c:v libx264 -preset slow \
            -movflags faststart -profile:v baseline -pix_fmt yuv420p \
            -ss 00:03 "$1"
else
    wf-recorder -o DP-1 -r 60 -c rawvideo -x yuv420p -m nut -f /dev/stdout |
        ffmpeg -f nut -i pipe:0 \
            -c:v libx264 -preset slow \
            -movflags faststart -profile:v baseline -pix_fmt yuv420p \
            -ss 00:03 "$1"
fi
