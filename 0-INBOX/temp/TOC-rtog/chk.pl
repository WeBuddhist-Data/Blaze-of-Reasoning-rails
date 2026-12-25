use strict; use warnings;
my (%L,$all); open my $r,'<','read/p1.txt' or die;
while(<$r>){ chomp; s/\r//; if(/^(\d+)([|+]) (.*)$/){ $L{$1}.=($2 eq '+'?"":"").$3; $all.=$3 } }
(my $flat=$all)=~s/[\s]//g;
open my $t,'<','parts/p1.tsv' or die; my ($n,$bad,%c,$prev)=(0,0); $prev=0;
while(<$t>){ chomp; my @f=split /\t/; $n++; $c{$f[1]}++;
 print "cols $n\n" unless @f==6;
 my ($ln,$cue,$ti)=@f[2,3,4];
 my $s=$L{$ln}//''; my $p=index($s,$cue);
 if($p<0){print "CUE missing row $n line $ln\n";$bad++}
 else { my $ok=0; while($p>=0){ my $b=$p==0?' ':substr($s,$p-1,1); $ok=1 if $b eq ' ' or $b eq "\xe0\xbc\x8d"; $p=index($s,$cue,$p+1)} 
   my $q=index($s,$cue); my $b3=$q>=3?substr($s,$q-3,3):''; $ok=1 if $q==0 or $b3 eq "\xe0\xbc\x8d" or substr($s,$q-1,1) eq ' ';
   print "CUE start row $n line $ln\n" unless $ok }
 (my $k=$ti)=~s/(\xe0\xbc\x8d|\xe0\xbc\x8b|\s)+$//; $k=~s/\s//g;
 if(index($flat,$k)<0){print "TITLE missing row $n\n";$bad++}
 my $u=$cue; utf8::decode($u); print "len ",length($u)," row $n\n" if length($u)<10||length($u)>40;
 print "order row $n\n" if $ln<$prev; $prev=$ln;
}
print "rows $n A=$c{A} B=$c{B} bad=$bad\n";
