use strict; use warnings; binmode STDOUT,':utf8';
open my $h,'<:utf8','source-snapshot.md' or die; my @S=<$h>; s/\r?\n// for @S;
open $h,'<:utf8','align.tsv' or die; my %m; for (<$h>) { my @f=split /\t/; $m{$f[4]}=$f[1] if $f[4] ne '-' }
open $h,'<:utf8','placed.tsv' or die; 
while (<$h>) { chomp; my @f=split /\t/; (my $n=$f[2])=~s/L//; next if $f[3]>0;
  my $k=$n-1; my @o; while ($k>=1 && $S[$k-1]=~/\S/ && length($S[$k-1])<=60 && !$m{$k}) { unshift @o,$k; $k-- }
  next unless @o; print "=== $f[0] $f[1] at L$n; unmatched lines above (block line before them: ", ($k>=1 && $S[$k-1]=~/\S/ ? ($m{$k} ? "root $m{$k}" : "prose") : "blank"), ")\n"; print "  $_| $S[$_-1]\n" for @o; print "  >$n| $S[$n-1]\n" }
