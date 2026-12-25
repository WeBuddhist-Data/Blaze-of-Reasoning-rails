use strict; use warnings; use utf8; binmode STDOUT,':utf8';
my $d='0-INBOX/temp/TX-rtog';
sub slurp { my $f=shift; open my $h,'<:raw',$f or die "open $f\n"; local $/; my $x=<$h>; utf8::decode($x); $x }
sub enc { my $p=shift; utf8::encode($p); $p }
my ($csrc)=map { my $p=$_; utf8::decode($p); $p } glob('1-SOURCES/Commentaries/*.md');
my ($rsrc)=map { my $p=$_; utf8::decode($p); $p } glob('1-SOURCES/Text/*.md');
die "commentary changed since snapshot\n" unless slurp(enc($csrc)) eq slurp("$d/source-snapshot.md");
die "root changed since snapshot\n" unless slurp(enc($rsrc)) eq slurp("$d/root-snapshot.md");
my $raw=slurp("$d/source-snapshot.md"); my $crlf=$raw=~/\r\n/; my @S=split /\n/,$raw,-1; s/\r$// for @S;
# root
my (@R,%V,@buf,@ids); my $fm=0;
for (split /\n/,slurp("$d/root-snapshot.md")) { s/\r$//; if ($fm<2 && /^---\s*$/) { $fm++; next } next if $fm<2; if (/^#/ || !/\S/) { @buf=(); next } push @buf,$_;
  if ($buf[-1]=~s/\s*\^([\w-]+)\s*$//) { push @ids,$1; $V{$1}=[@buf]; @buf=() } }
# proposals and reviewers' replacements
open my $h,'<:utf8',"$d/align.tsv" or die; my @A=map { s/\n//; [split /\t/,$_,-1] } <$h>;
my %pos; $pos{"$_->[1]:".($_->[2]+1)}=[$_->[4],$_->[5]] for grep { $_->[4] ne '-' } @A;
my %units; open $h,'<:utf8',"$d/units.tsv" or die; while (<$h>) { s/\n//; my ($id,$a,$b,$ln,$off,$fl)=split /\t/,$_,-1; push @{$units{$id}},{a=>$a,b=>$b,ln=>$ln,off=>$off,conf=>'H',src=>'match'} }
my %fix; my @err;
for my $f (sort glob("$d/fix-*.tsv")) { open $h,'<:utf8',$f or die; while (<$h>) { s/[\r\n]+$//; next unless /\S/; my ($id,$a,$b,$ln,$anchor,$conf,$note)=split /\t/; next unless $id && $id=~/^\d+-\d+$/;
    $ln=~s/^L//; my $off=index($S[$ln-1],$anchor);
    if ($off<0) { my @hit=grep { index($S[$_-1],$anchor)>=0 } ($ln-6..$ln+6); if (@hit==1) { $ln=$hit[0]; $off=index($S[$ln-1],$anchor) } else { push @err,"anchor not found $id L$ln $anchor"; next } }
    if ($off>0 && substr($S[$ln-1],0,$off)!~/(?:[\x{f0d}-\x{f14}]|[\x{f42}\x{f40}\x{f64}][\x{f71}-\x{f84}]*[ \x{a0}])[\s\x{a0}]*$/) { push @err,"cut without shad $id L$ln $anchor" }
    push @{$fix{$id}},{a=>$a,b=>$b,ln=>$ln,off=>$off,conf=>$conf,note=>$note//'',src=>'review'} } }
$units{$_}=$fix{$_} for keys %fix;
my @U; for my $id (@ids) { my @u=sort { $a->{a}<=>$b->{a} } @{$units{$id}||[]}; my $n=@{$V{$id}}; my $next=1;
  for (@u) { push @err,"line cover $id: unit $_->{a}-$_->{b}, expected from $next" unless $_->{a}==$next && $_->{b}>=$_->{a}; $next=$_->{b}+1 }
  push @err,"line cover $id ends ".($next-1)." of $n" unless $next==$n+1; push @U, map { {%$_,id=>$id,n=>$n} } @u }
# unplaced units take the position of the following unit of the same verse, or the previous unit
for my $i (0..$#U) { my $u=$U[$i]; next unless !defined $u->{ln} || $u->{ln} !~ /^\d+$/; push @err,"UNPLACED $u->{id} $u->{a}-$u->{b}" }
for my $i (1..$#U) { my ($p,$q)=@U[$i-1,$i]; next unless $p->{ln}=~/^\d+$/ && $q->{ln}=~/^\d+$/;
  push @err,"order: $p->{id}:$p->{a} L$p->{ln}+$p->{off} > $q->{id}:$q->{a} L$q->{ln}+$q->{off}" if $p->{ln}>$q->{ln} || ($p->{ln}==$q->{ln} && $p->{off}>$q->{off}) }
# keep the commentary's own stanza whole: move the embed up to its first line
{ open my $mv,'<',"$d/move.tsv" or die; my %m; while(<$mv>){ chomp; my($i,$a,$l)=split /\t/; $m{"$i:$a"}=$l }
  for (@U) { my $k="$_->{id}:$_->{a}"; next unless $m{$k}; $_->{ln}=$m{$k}; $_->{off}=0; delete $m{$k} } die "move not applied\n" if %m }
# merge neighbouring units of one verse that ended up at the same place
my @M; for (@U) { if (@M && $M[-1]{id} eq $_->{id} && $M[-1]{ln} eq $_->{ln} && $M[-1]{off} eq $_->{off}) { $M[-1]{b}=$_->{b} } else { push @M,$_ } }
if (@err) { print "$_\n" for @err; die scalar(@err)," problems; nothing written\n" }
# ids
my ($base)=$csrc=~m{([^/]+)\.md$}; my $dir="0-INBOX/$base";
my $splitrel="$dir/རྩ་བ། རྟོག་གེ་འབར་བའི་དུམ་བུར་ཕྱེས་པ།.md";
my (%ins,@split,%cnt); my ($whole,$part)=(0,0);
for my $u (@M) { my $link;
  if ($u->{a}==1 && $u->{b}==$u->{n}) { $link="![[$rsrc#^$u->{id}]]"; $whole++ }
  else { my $sid="$u->{id}".chr(ord('a')+$cnt{$u->{id}}++); push @split,[$sid,[@{$V{$u->{id}}}[$u->{a}-1..$u->{b}-1]]]; $link="![[$splitrel#^$sid]]"; $part++ }
  push @{$ins{$u->{ln}}{$u->{off}}},$link }
my @out; my $done=0;
for my $n (1..@S) { my $x=$S[$n-1]; my $at=$ins{$n};
  if (!$at) { push @out,$x; next }
  my @offs=sort { $a<=>$b } keys %$at; my $prev=0;
  for my $o (@offs) { if ($o>$prev) { my $seg=substr($x,$prev,$o-$prev); $seg=~s/[ \x{a0}\t]+$//; push @out,$seg if length $seg }
    push @out,'' if @out && $out[-1]=~/\S/; push @out,@{$at->{$o}},''; $done+=@{$at->{$o}}; $prev=$o }
  my $rest=substr($x,$prev); push @out,$rest if length $rest }
# one blank line around each block of embeds
my @c; for (@out) { next if $_ eq '' && @c && $c[-1] eq ''; push @c,$_ }
my $text=join("\n",@c); $text=~s/\n+$//; $text.="\n";
die "lost embeds\n" unless $done==@M;
mkdir enc($dir) unless -d enc($dir);
sub put { my ($f,$s)=@_; my $p=$f; utf8::encode($p); die "exists $p\n" if -e $p && !$ENV{OVER}; open my $o,'>:raw',$p or die $!; utf8::encode($s); print $o $s }
put("$dir/$base-transcluded.md",$text);
put($splitrel,"---\nsource_file: \"$rsrc\"\nstatus: draft\n---\n\n".join("\n\n",map { join("\n",@{$_->[1]})." ^$_->[0]" } @split)."\n");
open my $p,'>:utf8',"$d/placed.tsv" or die; print $p join("\t",$_->{id},"$_->{a}-$_->{b}","L$_->{ln}",$_->{off},$_->{conf},$_->{src},$_->{note}//''),"\n" for @M;
print "embeds ",scalar(@M)," (whole $whole, part $part), places ",scalar(map { keys %$_ } values %ins),", split verses ",scalar(keys %cnt),"\n";
my %cf; $cf{$_->{conf}}++ for @M; print join(' ',map{"$_=$cf{$_}"}sort keys %cf),"\n";
