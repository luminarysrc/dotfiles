function fish_greeting
    set_color blue
    echo '     ______           __          __  _       '
    echo '    / ____/___ ____  / /__  _____/ /_(_)___ _ '
    echo '   / /   / __ `/ _ \/ / _ \/ ___/ __/ / __ `/ '
    echo '  / /___/ /_/ /  __/ /  __(__  ) /_/ / /_/ /  '
    echo '  \____/\__,_/\___/_/\___/____/\__/_/\__,_/   '
    set_color normal
    command -v fastfetch &> /dev/null; or return

    # Colour the Caelestia logo like the login screen: arc + stars = secondary, swoosh = text colour.
    set -l args
    set -l scheme ~/.local/state/caelestia/scheme.json
    if test -r $scheme
        set -l json (string join '' < $scheme)
        for pair in 1:secondary 2:onSurface 3:secondary
            set -l slot (string split ':' $pair)
            set -l hex (string match -r '"'$slot[2]'"\s*:\s*"([0-9a-fA-F]{6})"' -- $json)[2]
            test -n "$hex"; or continue
            set -l rgb (math 0x(string sub -s 1 -l 2 $hex)) (math 0x(string sub -s 3 -l 2 $hex)) (math 0x(string sub -s 5 -l 2 $hex))
            set -a args --logo-color-$slot[1] "38;2;$rgb[1];$rgb[2];$rgb[3]"
        end
    end
    fastfetch --key-padding-left 5 $args
end
