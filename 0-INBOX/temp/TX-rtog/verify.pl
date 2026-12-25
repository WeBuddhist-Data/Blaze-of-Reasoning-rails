use strict; use warnings; use File::Glob qw(bsd_glob); binmode STDOUT,':utf8';
sub rd { my $f=shift; open my $h,'<:raw',$f or die "cannot open\n"; local $/; my $x=<$h>; utf8::decode($x); $x=~s/[\x{200b}\x{feff}\r]//g; $x }
my @o=bsd_glob('0-INBOX/*/*-transcluded.md'); my @s=bsd_glob('1-SOURCES/Commentaries/*.md'); my @rf=bsd_glob('1-SOURCES/Text/*.md'); die "files @o\n" unless @o==1 && @s==1 && @rf==1;
my $t=rd($o[0]); my $s=rd($s[0]); sub st { my $x=shift; $x=~s/\s+//g; $x }
(my $bare=$t)=~s/^!\[\[[^\]]*\]\]$//mg;
print "commentary text identical: ",(st($bare) eq st($s)?'yes':'NO'),"\n";
my %blk;
sub blocks { my $f=shift; my $p=$f; utf8::encode($p); my %b; my @cur; my $fm=0;
  for (split /\n/,rd($p)) { if ($fm<2 && /^---\s*$/) { $fm++; next } next if $fm<2; if (/^#/ || !/\S/) { @cur=(); next } my $x=$_; if ($x=~s/\s*\^([\w-]+)\s*$//) { die "duplicate id $1\n" if $b{$1}; push @cur,$x; $b{$1}=join('',@cur); @cur=() } else { push @cur,$x } } \%b }
my @l=split /\n/,$t; my ($emb,$bad,$dup,$inline,$spacing,$noshad,$points)=(0,0,0,0,0,0,0); my %used; my @seq; my $prevtext='';
for my $i (0..$#l) { my $x=$l[$i];
  if ($x=~/^!\[\[([^\]#]+)#\^([\w-]+)\]\]$/) { my ($f,$id)=($1,$2); $emb++; $blk{$f}//=blocks($f);
    $dup++ if $used{"$f#$id"}++; if (defined $blk{$f}{$id}) { push @seq,$blk{$f}{$id} } else { $bad++ }
    if ($i==0 || $l[$i-1]!~/^!\[\[/) { $points++; $spacing++ if $i>0 && $l[$i-1]=~/\S/;
      $noshad++ if $prevtext ne '' && $prevtext!~/^---/ && $prevtext!~/(?:[\x{f0d}-\x{f14}]|[\x{f42}\x{f40}\x{f64}][\x{f71}-\x{f84}]*[ \x{a0}]?)[\s\x{a0}\x{f20}-\x{f29}\x{f0b}]*$/ }
    $spacing++ if $i<$#l && $l[$i+1]=~/\S/ && $l[$i+1]!~/^!\[\[/ }
  else { $inline++ if $x=~/!\[\[/; $prevtext=$x if $x=~/\S/ } }
print "embeds $emb, unresolved $bad, repeated $dup, embeds not on own line $inline, spacing faults $spacing\n";
print "insertion points $points, cuts without shad $noshad\n";
my @root; my $fm=0; for (split /\n/,rd($rf[0])) { if ($fm<2 && /^---\s*$/) { $fm++; next } next if $fm<2 || /^#/ || !/\S/; (my $y=$_)=~s/\s*\^[\w-]+\s*$//; push @root,$y }
print "root reassembled from embeds equals source root: ",(st(join '',@seq) eq st(join '',@root)?'yes':'NO'),"\n";
