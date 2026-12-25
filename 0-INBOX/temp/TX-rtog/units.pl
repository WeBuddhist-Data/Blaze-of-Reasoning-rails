use strict; use warnings; binmode STDOUT,':utf8';
open my $h,'<:utf8','source-snapshot.md' or die; my @S=<$h>; s/\r?\n// for @S;
open $h,'<:utf8','align.tsv' or die; my @r=map { s/\n//; [split /\t/,$_,-1] } <$h>;
# gap text between two matched clauses
sub gap { my ($p,$q)=@_; my ($l1,$o1,$t1)=($p->[4],$p->[5],$p->[7]); my ($l2,$o2)=($q->[4],$q->[5]);
  my $s=''; if ($l1==$l2) { $s=substr($S[$l1-1],$o1+length($t1),$o2-$o1-length($t1)) } else { $s=substr($S[$l1-1],$o1+length($t1)); $s.=$S[$_-1] for $l1+1..$l2-1; $s.=substr($S[$l2-1],0,$o2) } $s=~s/[\s\x{a0}\x{200b}\x{feff}\x{f0d}-\x{f14}\x{f0b}]//g; $s }
my @u; my $prev;
for my $x (@r) { if ($x->[4] eq '-') { push @u,{id=>$x->[1],rows=>[$x],un=>1}; $prev=undef; next }
  if ($prev && $prev->[1] eq $x->[1] && $prev->[2]+1==$x->[2] && gap($prev,$x) eq '') { push @{$u[-1]{rows}},$x } else { push @u,{id=>$x->[1],rows=>[$x]} } $prev=$x }
my %n; $n{$_->{id}}++ for @u; my %tot; $tot{$_->[1]}++ for @r;
open my $o,'>:utf8','units.tsv' or die; my %c;
for my $u (@u) { my @w=@{$u->{rows}}; my @f;
  if ($u->{un}) { push @f,'UNMATCHED' } else {
    push @f,'PROSE' if grep { $_->[5]>0 || length($S[$_->[4]-1])>80 } @w;
    push @f,'LOW' if grep { $_->[3]<0.7 } @w; }
  push @f,'PARTS' if $n{$u->{id}}>1;
  $c{"@f"}++;
  print $o join("\t",$u->{id},$w[0][2]+1,$w[-1][2]+1,$w[0][4],$w[0][5],"@f"),"\n" }
print scalar(@u)," units; verses in parts ",scalar(grep{$n{$_}>1}keys %n),"\n"; print "[$_] $c{$_}\n" for sort keys %c;
my %pc; $pc{$n{$_}}++ for keys %n; print "parts per verse: ",join(' ',map{"$_:$pc{$_}"}sort keys %pc),"\n";
