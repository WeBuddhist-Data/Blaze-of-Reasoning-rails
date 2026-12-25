use strict; use warnings;
open my $s,'<:encoding(UTF-8)','source-snapshot.md' or die; my @l=<$s>; chomp @l; s/\r$// for @l;
my $all=join('',@l); $all=~s/\s+//g;
open my $t,'<:encoding(UTF-8)','parts/p5.tsv' or die;
binmode STDOUT,':utf8';
my ($n,$bad,%c,$prev)=(0,0);
$prev=0;
while(my $r=<$t>){chomp $r; my @f=split /\t/,$r; $n++; $c{$f[1]}++;
 die "cols $n" unless @f==6;
 my ($lv,$cl,$N,$cue,$title)=@f;
 my $line=$l[$N-1]; my $p=index($line,$cue);
 if($p<0){print "row $n: cue not on line $N\n";$bad++}
 elsif($p>0 && substr($line,$p-1,1)!~/[ \x{0F0D}\x{0F0E}]/){print "row $n: cue start not after shad/space\n";$bad++}
 my $len=length $cue; if($len<10||$len>40){print "row $n: cue length $len\n";$bad++}
 (my $k=$title)=~s/[\x{0F0D}\x{0F0B}]+$//; $k=~s/\s+//g;
 if(index($all,$k)<0){print "row $n: title not found\n";$bad++}
 if($N<=$prev){print "row $n: order\n";$bad++} $prev=$N;
}
print "rows $n A=$c{A} B=$c{B} bad=$bad\n";
