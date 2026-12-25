use strict; use warnings; use utf8; binmode STDOUT,':utf8';
my $d='0-INBOX/temp/TOC-rtog';
open my $h,'<:utf8',"$d/source-snapshot.md" or die; my @l=<$h>; s/\r?\n// for @l; s/[\x{200b}\x{feff}]//g for @l;
my $tot=0; $tot+=length for @l; my $N=6; my $per=$tot/$N;
my ($p,$acc,$start,@r)=(1,0,1);
for my $i (0..$#l) { $acc+=length $l[$i]; my $end=$i==$#l;
  # cut near the target size, at a blank line
  if (!$end && $p<$N && $acc>=$per*$p && $l[$i]!~/\S/) { $end=1 }
  if ($end) { push @r,[$p,$start,$i+1]; $p++; $start=$i+2 } }
for (@r) { my ($p,$a,$b)=@$_; open my $o,'>:utf8',"$d/read/p$p.txt" or die; my ($rows,$ch)=(0,0);
  for my $n ($a..$b) { my $x=$l[$n-1]; next unless $x=~/\S/; $ch+=length $x; my $sep='|';
    while (length $x>500) { my $cut=substr($x,0,500)=~/^(.*[།༔][\s\x{a0}]*)/s ? length $1 : 500; print $o "$n$sep ",substr($x,0,$cut),"\n"; $x=substr($x,$cut); $sep='+'; $rows++ }
    print $o "$n$sep $x\n" if length $x; $rows++ }
  print "p$p lines $a-$b rows $rows chars $ch\n" }
