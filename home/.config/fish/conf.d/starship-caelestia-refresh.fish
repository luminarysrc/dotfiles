# Rebuild the Starship config when Caelestia re-renders the wallpaper palette, so open shells recolour at the next prompt.
function __starship_caelestia_refresh --on-event fish_prompt
    set -l pal ~/.local/state/caelestia/theme/starship-palette.toml
    set -l out ~/.cache/starship/caelestia.toml
    test -r $pal; or return
    if not test -e $out; or test $pal -nt $out; or test ~/.config/starship.toml -nt $out
        begin; echo 'palette = "caelestia"'; cat ~/.config/starship.toml $pal; end > $out
    end
end
