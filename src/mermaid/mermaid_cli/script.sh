#!/bin/bash

## VIASH START
## VIASH END

set -eo pipefail

[[ "$par_no_font_embed" == "false" ]] && unset par_no_font_embed
[[ "$par_quiet" == "false" ]] && unset par_quiet

# Write the puppeteer options to a file; jq fails early on invalid JSON.
puppeteer_config_file=$(mktemp --suffix=.json)
trap 'rm -f "$puppeteer_config_file"' EXIT
jq . <<< "$par_puppeteer_config" > "$puppeteer_config_file"

cmd_args=(
  --input "$par_input"
  --output "$par_output"
  ${par_artefacts:+--artefacts "$par_artefacts"}
  ${par_config_file:+--configFile "$par_config_file"}
  ${par_css_file:+--cssFile "$par_css_file"}
  --puppeteerConfigFile "$puppeteer_config_file"
  ${par_output_format:+--outputFormat "$par_output_format"}
  ${par_theme:+--theme "$par_theme"}
  ${par_size:+--size "$par_size"}
  ${par_background_color:+--backgroundColor "$par_background_color"}
  ${par_svg_id:+--svgId "$par_svg_id"}
  ${par_scale:+--scale "$par_scale"}
  ${par_no_font_embed:+--no-font-embed}
  ${par_pdf_paper_format:+--pdf-paper-format "$par_pdf_paper_format"}
  ${par_quiet:+--quiet}
  ${meta_cpus:+--jobs "$meta_cpus"}
)

icon_packs=()
if [ -n "$par_icon_packs_names_and_urls" ]; then
  IFS=";" read -ra icon_packs <<< "$par_icon_packs_names_and_urls"
fi
if [ -n "$par_icon_pack_files" ]; then
  IFS=";" read -ra icon_pack_files <<< "$par_icon_pack_files"
  for f in "${icon_pack_files[@]}"; do
    f=$(realpath "$f")
    prefix=$(jq -er .prefix "$f")
    icon_packs+=("${prefix}#file://${f}")
  done
fi
if [ ${#icon_packs[@]} -gt 0 ]; then
  cmd_args+=(--iconPacksNamesAndUrls "${icon_packs[@]}")
fi

if [ -n "$par_artefacts" ]; then
  mkdir -p "$par_artefacts"
fi

mmdc "${cmd_args[@]}"
