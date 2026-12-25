use strict; use warnings; use utf8; binmode STDOUT,':utf8';
sub sy { my $x=shift; $x=~s/[\x{200b}\x{feff}]//g; join ' ', grep { length } split /[^\x{f40}-\x{fbc}\x{f00}]+/, $x }
open my $h,'<:utf8','source-snapshot.md' or die; my @S=<$h>; s/\r?\n// for @S; my @Y=map { " ".sy($_)." " } @S;
open $h,'<:utf8','align.tsv' or die; my @r=map { s/\n//; [split /\t/,$_,-1] } <$h>;
my @m=grep { $_->[4] ne '-' } @r; my $n=0;
for my $i (0..$#m) { my $x=$m[$i]; next if $x->[2] && $i && $m[$i-1][1] eq $x->[1];  # first matched line of a verse
  my $lo=$i ? $m[$i-1][4] : 1; my $k=sy($x->[6]);
  my @alt=grep { index($Y[$_-1]," $k ")>=0 && $_!=$x->[4] } $lo..$x->[4]+40;
  if (@alt) { $n++; print "$x->[1] #$x->[2] chosen L$x->[4] sim$x->[3] prevL$lo alt @alt\n" } }
print "$n\n";
