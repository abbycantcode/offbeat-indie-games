#!/usr/bin/env bash
# Assemble the checked outputs from the independent release tests.
set -euo pipefail
cd "$(dirname "$0")/.."
suites=(combat depth hollow journal slough survival wings native)
for log in "${suites[@]}" build export import physics photo rate panel capture foot arrivals roundtrip scene_export bench reel-qa editor-pack edit-launch edit-import; do
    test -s "logs/$log.log"
    if grep -E '^FAIL|^ERROR:|SCRIPT ERROR|^Leaked instance' "logs/$log.log"; then exit 1; fi
done
for suite in "${suites[@]}"; do
    count="$(grep -c '^PASS ' "logs/$suite.log")"
    grep -Fxq "$suite  $count passes" logs/build.log
done
test "$(grep -c '^PASS' logs/foot.log)" -eq 9
test "$(grep -c '^PASS' logs/reel-qa.log)" -eq 3
test "$(grep -c '^PASS' logs/roundtrip.log)" -eq 21
test "$(grep -c '^PASS' logs/arrivals.log)" -eq 7
test "$(grep -c '^PASS Station.* • .* placements' logs/scene_export.log)" -eq 7
test "$(grep -c '^PASS.*camera poses, five rays' logs/scene_export.log)" -eq 7
grep -Fq 'Panel size (1920, 1200)' logs/panel.log
grep -Fq 'Combat 3' logs/panel.log
test "$(grep -c '^Combat' logs/rate.log)" -eq 2
grep -Fq 'PASS Miss ray' logs/physics.log
test ! ../../The-Ossuary-Line.x86_64 -nt verification/Transmission.mp4
test ! ../../The-Ossuary-Line.x86_64 -nt ../../The-Ossuary-Line-Linux-x86_64.tar.gz
tar -xOzf ../../The-Ossuary-Line-Linux-x86_64.tar.gz The-Ossuary-Line/The-Ossuary-Line.x86_64 | cmp - ../../The-Ossuary-Line.x86_64
for source in src/*; do cmp "$source" "game/${source#src/}"; done
unzip -tq ../../The-Ossuary-Line-Blender.zip
unzip -tq ../../The-Ossuary-Line-Godot.zip
grep -q '^PASS Standalone Godot project' logs/editor-pack.log
test ! ../../The-Ossuary-Line.x86_64 -nt verification/Arrivals.mp4
test ! ../../The-Ossuary-Line.x86_64 -nt logs/reel-qa.log
{
    cat logs/build.log
    grep "^PASS" logs/editor-pack.log
    for suite in "${suites[@]}" physics; do
        printf '\n%s\n' "$suite"
        grep '^PASS ' "logs/$suite.log"
    done
    printf '\nPackaged Linux archive, two processes, isolated X11 display\n'
    cat logs/foot.log
    printf '\n720p frame samples\n'
    cat logs/rate.log
    cat logs/panel.log
    printf '\nCinematics\n'
    grep -h '^PASS' logs/{arrivals,reel-qa}.log
    grep 'recorded in' logs/capture.log
    for movie in verification/{Transmission,Arrivals}.mp4; do
        echo "$movie"
        ffprobe -v error -show_entries stream=codec_name,width,height,duration,channels,sample_rate,nb_frames -of compact "$movie"
        ffmpeg -nostdin -v error -xerror -i "$movie" -f null -
    done
    printf '\nBlender, camera and scene interchange\n'
    grep -h '^PASS' logs/{bench,scene_export}.log
} >logs/results.txt
cp logs/results.txt verification/checks.txt
cd verification
sha256sum ../../../The-Ossuary-Line{.x86_64,-Linux-x86_64.tar.gz,-Blender.zip,-Godot.zip} ../atelier/Aftergrowth.blend ../atelier/Stations/*.blend ../media/aftergrowth.glb *.mp4 checks.txt *.jpg >SHA256SUMS
sha256sum -c SHA256SUMS
