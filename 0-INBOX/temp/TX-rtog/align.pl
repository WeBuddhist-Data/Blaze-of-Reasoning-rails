use strict; use warnings; use utf8; binmode STDOUT,':utf8';
my $d='0-INBOX/temp/TX-rtog';
sub lines { open my $h,'<:utf8',"$d/$_[0]" or die; my @l=<$h>; s/\r?\n// for @l; @l }
sub syl { my $x=shift; $x=~s/[\x{200b}\x{feff}]//g; grep { length } split /[^\x{f40}-\x{fbc}\x{f00}]+/, $x }
# root lines: [id, n-in-verse, text]
my (@R,@buf,$fm); $fm=0;
for (lines('root-snapshot.md')) { if ($fm<2 && /^---\s*$/) { $fm++; next } next if $fm<2;
  if (/^#/ || !/\S/) { die "stanza without id: @buf\n" if @buf; next }
  push @buf,$_; if ($buf[-1]=~s/\s*\^([\w-]+)\s*$//) { my $id=$1; my $k=0; push @R,[$id,$k++,$_] for @buf; @buf=() } }
# commentary clauses: [line, offset, text]
my @S=lines('source-snapshot.md'); my @C; my $start=0; my $fc=0;
for my $i (0..$#S) { my $x=$S[$i]; if ($fc<2 && $x=~/^---\s*$/) { $fc++; next } next if $fc<2; next unless $x=~/\S/;
  my $off=0;
  while ($x=~/\G(.*?(?:[\x{f0d}-\x{f14}]+[\s\x{a0}]*(?:[\x{f0d}-\x{f14}]+[\s\x{a0}]*)*|[\x{f42}\x{f40}\x{f64}][\x{f71}-\x{f84}]*[ \x{a0}]+|$))/gs) { last unless length $1; push @C,[$i+1,$off,$1]; $off=pos $x } }
my @cs=map { [syl($_->[2])] } @C; my @rs=map { [syl($_->[2])] } @R;
my %idx; for my $j (0..$#C) { my $s=$cs[$j]; next if @$s<3 || @$s>16; my %seen; for (0..$#$s-1) { my $b="$s->[$_] $s->[$_+1]"; push @{$idx{$b}},$j unless $seen{$b}++ } }
sub lcs { my ($a,$b)=@_; my @p=(0)x(@$b+1); for my $x (@$a) { my $diag=0; for my $k (1..@$b) { my $t=$p[$k]; if ($x eq $b->[$k-1]) { $p[$k]=$diag+1 } elsif ($p[$k-1]>$p[$k]) { $p[$k]=$p[$k-1] } $diag=$t } } $p[-1] }
my @cand;
for my $i (0..$#R) { my $s=$rs[$i]; my %c; for (0..$#$s-1) { $c{$_}=1 for @{$idx{"$s->[$_] $s->[$_+1]"}||[]} }
  for my $j (keys %c) { my $sim=2*lcs($s,$cs[$j])/(@$s+@{$cs[$j]}); push @{$cand[$i]},[$j,$sim] if $sim>=0.55 } }
# heaviest increasing chain
my $N=@C+2; my @fw=(undef)x($N+1);
sub upd { my ($p,$v)=@_; for (; $p<=$N; $p+=$p&-$p) { $fw[$p]=$v if !$fw[$p] || $fw[$p][0]<$v->[0] } }
sub qry { my $p=shift; my $b; for (; $p>0; $p-=$p&-$p) { $b=$fw[$p] if $fw[$p] && (!$b || $b->[0]<$fw[$p][0]) } $b }
my (%prevrow,$best);
for my $i (0..$#R) { my %row; my @new;
  for (@{$cand[$i]||[]}) { my ($j,$sim)=@$_; my $w=$sim**4; my $q=qry($j); my ($sc,$bk)=$q ? ($q->[0],$q) : (0,undef);
    for my $gap (1,2) { my $a=$prevrow{$j-$gap}; if ($a && $a->[0]+0.5/$gap>$sc) { $sc=$a->[0]+0.5/$gap; $bk=$a } }
    my $node=[$sc+$w,$bk,$i,$j,$sim]; $row{$j}=$node; push @new,$node }
  for (@new) { upd($_->[3]+1,$_); $best=$_ if !$best || $best->[0]<$_->[0] }
  %prevrow=%row }
my @m; for (my $n=$best; $n; $n=$n->[1]) { $m[$n->[2]]=[$n->[3],$n->[4]] }
open my $o,'>:utf8',"$d/align.tsv" or die;
my ($hit,$ex)=(0,0); my %v;
for my $i (0..$#R) { my ($id,$k,$t)=@{$R[$i]}; my $m=$m[$i];
  if ($m) { my $c=$C[$m->[0]]; $hit++; $ex++ if $m->[1]>0.99; $v{$id}++; print $o join("\t",$i,$id,$k,sprintf('%.2f',$m->[1]),$c->[0],$c->[1],$t,$c->[2]),"\n" }
  else { $v{$id}+=0; print $o join("\t",$i,$id,$k,0,'-','-',$t,''),"\n" } }
my %tot; $tot{$_->[0]}++ for @R;
print "root lines ",scalar @R," matched $hit exact $ex; verses ",scalar keys %tot," full ",scalar(grep{$v{$_}==$tot{$_}}keys %tot)," partial ",scalar(grep{$v{$_}&&$v{$_}<$tot{$_}}keys %tot)," none ",scalar(grep{!$v{$_}}keys %tot),"\n";
my (%ch); for my $id (keys %tot) { my ($c)=$id=~/^(\d+)/; $ch{$c}[$v{$id}==$tot{$id}?0:$v{$id}?1:2]++ }
print "ch$_ full ",$ch{$_}[0]//0," partial ",$ch{$_}[1]//0," none ",$ch{$_}[2]//0,"\n" for sort { $a<=>$b } keys %ch;
