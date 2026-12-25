use strict; use warnings; binmode STDOUT,':utf8';
open my $h,'<:utf8','source-snapshot.md' or die; my @S=<$h>; s/\r?\n// for @S;
open $h,'<:utf8','align.tsv' or die; my ($n,@r)=(0);
while (<$h>) { s/\n//; my @f=split /\t/,$_,-1; next if $f[4] eq '-'; my $len=length $S[$f[4]-1]; if ($len>80 || $f[5]>0) { $n++; push @r,"$f[1] #$f[2] L$f[4] off$f[5] len$len sim$f[3] | $f[6] || $f[7]" } }
print "$n\n",join("\n",@r),"\n";
