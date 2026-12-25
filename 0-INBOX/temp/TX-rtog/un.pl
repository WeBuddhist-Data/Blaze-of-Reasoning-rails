use strict; use warnings; binmode STDOUT,':utf8';
open my $h,'<:utf8','align.tsv' or die; while (<$h>) { s/\n//; my @f=split /\t/,$_,-1; my %w=map{$_=>1}qw(0-1 2-13 3-359 4-77 5-114 7-30 8-97 9-232 10-16 11-6 3-102 3-138 3-292 3-297 9-30 9-137 9-207); print "$f[1] #$f[2] L$f[4] | $f[6]  || $f[7]\n" if $w{$f[1]} && ($f[4] eq '-' || $f[1]=~/^(3-102|3-138|3-292|3-297|9-137)$/) }
