use strict; use warnings; binmode STDOUT,':utf8';
open my $h,'<:utf8','source-snapshot.md' or die; my @l=<$h>; s/\r?\n// for @l;
for (@ARGV) { my ($a,$b,$m)=split /:/; $m||=130; print "----\n"; for my $n ($a..$b) { my $x=$l[$n-1]; next unless $x=~/\S/; print "$n| ", (length($x)>$m ? substr($x,0,$m/2)." … ".substr($x,-$m/2) : $x), "\n" } }
