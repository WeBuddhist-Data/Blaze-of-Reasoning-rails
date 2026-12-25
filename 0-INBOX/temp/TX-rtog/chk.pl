use strict; use warnings; binmode STDOUT,':utf8';
open my $h,'<:utf8','align.tsv' or die; my %v; my @ord;
while (<$h>) { s/\n//; my @f=split /\t/,$_,-1; push @ord,$f[1] unless $v{$f[1]}; push @{$v{$f[1]}},\@f }
my ($split,$low,$un)=(0,0,0); my @rep;
for my $id (@ord) { my @r=@{$v{$id}}; my @m=grep { $_->[4] ne '-' } @r;
  my $why='';
  $why.=" unmatched:".join(',',map {$_->[2]+1} grep { $_->[4] eq '-' } @r) if @m<@r;
  if (@m) { my @L=map {$_->[4]} @m; my $span=$L[-1]-$L[0]; $why.=" span:$span" if $span>@r+1;
    my $min=1; $_->[3]<$min and $min=$_->[3] for @m; $why.=" min:$min" if $min<0.75 }
  push @rep,"$id L".join('/',map { $_->[4] } @r).$why if $why }
print scalar(@rep)," verses to look at\n", join("\n",@rep),"\n";
