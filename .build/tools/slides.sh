#!/bin/bash
# slides.sh <key>  -> carousel slide buttons for that page, from gallery.json + dims.tsv
# A piece with "stack": [more slugs] is a multi-slide carousel: it shows as one photo stack whose
# cover is the piece itself; data-stack lists every slide for the full-size viewer.
D="$(dirname "$0")/../gallery"
jq -r --arg key "$1" --rawfile dims "$D/dims.tsv" '
  ($dims | split("\n") | map(select(length>0) | split("\t") | {(.[0]): {w: (.[1]|tonumber), h: (.[2]|tonumber)}}) | add) as $d
  | .[$key][]
  | . as $it | ($d[$it.slug] // {w:1080,h:1350}) as $s
    | (if $it.stack then ([$it.slug] + $it.stack) else [] end) as $all
    | ($it.stack_noun // "slide") as $noun
    | "    <button class=\"slide" + (if $it.video then " is-video" else "" end) + (if $it.stack then " is-stack" else "" end) + "\" type=\"button\"" + " style=\"--ar: " + ($s.w|tostring) + " / " + ($s.h|tostring) + "\""
    + " data-title=\"" + ($it.title|@html) + "\" data-desc=\"" + ($it.desc|@html) + "\""
    + (if $it.link then " data-link=\"" + ($it.link|@html) + "\" data-link-label=\"" + ($it.link_label|@html) + "\"" else "" end)
    + (if $it.kicker then " data-kicker=\"" + ($it.kicker|@html) + "\"" else "" end)
    + (if $it.tools then " data-tools=\"" + ($it.tools|@html) + "\"" else "" end)
    + (if $it.goal then " data-goal=\"" + ($it.goal|@html) + "\"" else "" end)
    + (if $it.industry then " data-industry=\"" + ($it.industry|@html) + "\"" else "" end)
    + (if $it.stack then " data-stack=\"" + ($all | map("images/work/" + . + ".jpg") | tojson | @html) + "\" data-stack-noun=\"" + ($noun|@html) + "\"" else "" end)
    + " data-slug=\"" + ($it.slug | gsub("/"; "-")) + "\""
    + " data-thumb=\"images/work/thumbs/" + $it.slug + ".jpg\">"
    + (if $it.video
       then "<video data-src=\"images/work/" + $it.slug + ".mp4\" data-poster=\"images/work/" + $it.slug + ".jpg\" muted loop playsinline preload=\"none\" aria-label=\"" + ($it.title|@html) + "\"></video>"
       else "<img data-src=\"images/work/" + $it.slug + ".jpg\" alt=\"" + ($it.title|@html) + "\" width=\"" + ($s.w|tostring) + "\" height=\"" + ($s.h|tostring) + "\">" end)
    + (if $it.stack then "<span class=\"stack-badge\">" + ($all|length|tostring) + " " + $noun + "s</span>" else "" end)
    + "</button>"
' "$D/gallery.json"
