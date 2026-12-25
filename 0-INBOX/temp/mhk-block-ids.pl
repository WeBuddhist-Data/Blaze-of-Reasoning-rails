# add chapter headings (from the printed table of contents) and block IDs to the MHK root
use strict; use warnings; use utf8; binmode STDOUT,':utf8';
my $src='1-SOURCES/Text/དབུ་མ་སྙིང་པོ།རྩ་བ།.md'; utf8::encode($src);
my $out=$ARGV[0]||'0-INBOX/temp/mhk-preview.md';
open my $h,'<:raw',$src or die "open: $!"; local $/; my $orig=<$h>; close $h; utf8::decode($orig);
die "already has ids\n" if $orig=~/\^\d+-\d+/;
my @l=split /\r\n/,$orig,-1;
my @title=(
 'བྱང་ཆུབ་ཀྱི་སེམས་མི་གཏོང་བའི་ལེའུ་སྟེ་དང་པོ།',
 'ཐུབ་པའི་བརྟུལ་ཞུགས་ལ་ཡང་དག་པར་བསྟན་པའི་ལེའུ་སྟེ་གཉིས་པ།',
 'དེ་ཁོ་ན་ཉིད་ཀྱི་ཤེས་པ་ཚོལ་བའི་ལེའུ་སྟེ་གསུམ་པ།',
 'དེ་ཁོ་ན་ཉིད་ལ་འཇུག་པའི་ལེའུ་སྟེ་བཞི་པ།',
 'རྣལ་འབྱོར་སྤྱོད་པ་པའི་དེ་ཁོ་ན་ཉིད་གཏན་ལ་དབབ་པ་ལ་འཇུག་པ་སྟེ་ལེའུ་ལྔ་པ།',
 'གྲངས་ཅན་གྱི་དེ་ཁོ་ན་ཉིད་ལ་འཇུག་པ་སྟེ་ལེའུ་དྲུག་པ།',
 'བྱེ་བྲག་པའི་དེ་ཁོ་ན་ཉིད་ལ་འཇུག་པ་སྟེ་ལེའུ་བདུན་པ།',
 'རིག་བྱེད་ཀྱི་མཐའ་རྒྱུར་སྨྲ་བའི་དེ་ཁོ་ན་ཉིད་ལ་འཇུག་པ་སྟེ་ལེའུ་བརྒྱད་པ།',
 'དཔྱོད་པའི་དེ་ཁོ་ན་ཉིད་གཏན་ལ་དབབ་པ་ལ་འཇུག་པ་སྟེ་ལེའུ་དགུ་པ།',
 'ཐམས་ཅད་མཁྱེན་པ་ཉིད་དུ་གྲུབ་པ་བསྟན་པ་སྟེ་ལེའུ་བཅུ་པ།',
 'བསྟོད་པ་དང་མཚན་བསྟན་པའི་ལེའུ་སྟེ་བཅུ་གཅིག་པ།');
die "no frontmatter\n" unless $l[0] eq '---'; my $fm=1; $fm++ while $l[$fm] ne '---';
my @res=(@l[0..$fm-1],'verse_id_format: chapter-verse','---');
my ($ch,$n,$blocks,$colo,@count)=(0,0,0,0); my $ncolo=0;
for my $i ($fm+1..$#l) { my $x=$l[$i];
  my $first=$x=~/\S/ && ($i==$fm+1 || $l[$i-1]!~/\S/);
  my $last=$x=~/\S/ && ($i==$#l || $l[$i+1]!~/\S/);
  # the block after the title block opens chapter 1; each chapter colophon closes its chapter
  if ($first && (($ch==0 && $blocks==1) || ($colo && $ch<11))) { $ch++; $n=0; $colo=0; push @res,"## $title[$ch-1] ^$ch-0",'' }
  if ($last) { $n++; $blocks++; $count[$ch]=$n; $colo=1 if $first && $x=~/(?:ལེའུ་སྟེ་|སྟེ་ལེའུ་)[^།]*(?:པ|པོ)འོ།/; $ncolo++ if $first && $x=~/(?:ལེའུ་སྟེ་|སྟེ་ལེའུ་)[^།]*(?:པ|པོ)འོ།/; $x.=($x=~/ $/?'':' ')."^$ch-$n" }
  push @res,$x }
my $new=join("\r\n",@res);
die "chapters $ch, colophons $ncolo\n" unless $ch==11 && $ncolo==11;
# check: removing what was added gives back the original exactly
(my $back=$new)=~s/\r\nverse_id_format: chapter-verse(?=\r\n---)//;
$back=~s/## [^\r\n]* \^\d+-0\r\n\r\n//g;
$back=~s/ ?\^\d+-\d+(?=\r\n|$)//gm unless 0;
(my $o2=$orig)=~s/ (?=\r\n|$)//g; (my $b2=$back)=~s/ (?=\r\n|$)//g;
die "text changed\n" unless $o2 eq $b2;
my %seen; while ($new=~/\^(\d+-\d+)(?=\r|$)/g) { die "duplicate $1\n" if $seen{$1}++ }
print "ids ",scalar(keys %seen)," (headings 11, blocks $blocks); per chapter: ",join(' ',map { "$_=$count[$_]" } 0..11),"\n";
utf8::encode($new); open my $w,'>:raw',($ARGV[0]?$src:$out) or die; print $w $new;
