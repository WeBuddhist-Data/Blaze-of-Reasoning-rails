use strict; use warnings; binmode STDOUT,':utf8';
open my $h,'<:utf8','source-snapshot.md' or die; my @S=<$h>; s/\r?\n// for @S;
open $h,'<:utf8','align.tsv' or die; my @r=map { s/\n//; [split /\t/,$_,-1] } <$h>;
open $h,'<:utf8','units.tsv' or die; my @u=map { s/\n//; [split /\t/,$_,-1] } <$h>;
my %flag; for (@u) { $flag{$_->[0]}=1 if $_->[5]=~/PROSE|LOW|UNMATCHED/ }
my %rows; my @ord; for (@r) { push @ord,$_->[1] unless $rows{$_->[1]}; push @{$rows{$_->[1]}},$_ }
my %units; push @{$units{$_->[0]}},$_ for @u;
my @f=grep { $flag{$_} } @ord; print scalar(@f)," verses flagged\n";
my $per=int((@f+2)/3);
for my $p (1..3) { my @g=splice @f,0,$per; open my $o,'>:utf8',"review-$p.txt" or die;
  for my $id (@g) { print $o "\n=================== VERSE $id\n";
    my @w=@{$rows{$id}};
    for (@w) { print $o "  root $id:",$_->[2]+1,"  $_->[6]\n" }
    print $o "  proposal:\n"; for (@{$units{$id}}) { print $o "    lines $_->[1]-$_->[2]  ", ($_->[3]=~/^\d+$/ ? "L$_->[3] offset $_->[4]" : "NOT PLACED"), "  [$_->[5]]\n" }
    # excerpt
    my %mark; for (@{$units{$id}}) { push @{$mark{$_->[3]}},[$_->[4],"\x{27e6}$id:$_->[1]-$_->[2]\x{27e7}"] if $_->[3]=~/^\d+$/ }
    my @ls=sort { $a<=>$b } keys %mark;
    my ($lo,$hi);
    if (@ls) { ($lo,$hi)=($ls[0],$ls[-1]) } else { # bracket by neighbours
      my ($i)=grep { $ord[$_] eq $id } 0..$#ord; my ($pl)=map { $_->[4] } reverse grep { $_->[4] ne '-' } @{$rows{$ord[$i-1]}||[]}; my ($nl)=map { $_->[4] } grep { $_->[4] ne '-' } @{$rows{$ord[$i+1]||$id}}; $lo=$pl||1; $hi=$nl||$lo+10 }
    my ($pi)=grep { $w[$_][4] eq '-' } 0..$#w; if (defined $pi && $pi==$#w) { $hi+=14 }
    my $from=$lo-4<1?1:$lo-4; my $to=$hi+6>@S?scalar(@S):$hi+6; $to=$from+45 if $to>$from+45;
    print $o "  commentary:\n";
    for my $n ($from..$to) { my $x=$S[$n-1]; next unless $x=~/\S/;
      if ($mark{$n}) { for (sort { $b->[0]<=>$a->[0] } @{$mark{$n}}) { substr($x,$_->[0],0)=$_->[1] } }
      if (length($x)>700) { my @pos; while ($x=~/\x{27e6}/g) { push @pos,pos($x) } my @keep=([0,200],[length($x)-300,length($x)]); push @keep,[$_-250,$_+300] for @pos;
        @keep=sort { $a->[0]<=>$b->[0] } @keep; my @mg; for (@keep) { my ($s,$e)=@$_; $s=0 if $s<0; $e=length($x) if $e>length($x); if (@mg && $s<=$mg[-1][1]) { $mg[-1][1]=$e if $e>$mg[-1][1] } else { push @mg,[$s,$e] } }
        $x=join(' …… ',map { substr($x,$_->[0],$_->[1]-$_->[0]) } @mg) }
      print $o "  L$n\t$x\n" } }
  close $o; print "review-$p: ",scalar(@g)," verses, ",-s "review-$p.txt"," bytes\n" }
