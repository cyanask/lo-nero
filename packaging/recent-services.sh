#!/bin/bash
# SPDX-License-Identifier: MPL-2.0
# Route only the existing BackingComp constructor. All other services remain unchanged.
set -euo pipefail
[[ $# == 3 && -f "$1" && ! -e "$2" && ! -L "$2" && "$1" != "$2" ]] || exit 2
case "$3" in
    '$LO_LIB_DIR/libNeroRecent.dylib'|'$BRAND_BASE_DIR/Resources/NeroRecent/libNeroRecent.dylib') ;;
    *) exit 3 ;;
esac
export NERO_VIEW_URI="$3"
/usr/bin/perl -0777 -ne '
    my $start = q{<implementation name="com.sun.star.comp.sfx2.BackingComp" constructor="com_sun_star_comp_sfx2_BackingComp_get_implementation"><service name="com.sun.star.frame.StartModule"/><service name="com.sun.star.frame.ProtocolHandler"/></implementation>};
    my $count = s/\Q$start\E//g;
    die "Unexpected BackingComp definition" unless $count == 1;
    $start =~ s/com_sun_star_comp_sfx2_BackingComp_get_implementation/lo_nero_StartCenter_get_implementation/;
    my $component = q{<component loader="com.sun.star.loader.SharedLibrary" environment="gcc3" uri="vnd.sun.star.expand:} . $ENV{NERO_VIEW_URI} . q{">} . $start . q{</component>};
    s{</components>\s*\z}{$component</components>\n} or die "Unexpected component registry";
    print;
' "$1" > "$2"
xmllint --noout "$2"
