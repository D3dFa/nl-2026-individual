use strict;
use warnings;

my @numbers;
while (my $line = <STDIN>) {
    for my $token (split /\s+/, $line) {
        next if $token eq '';
        die "Invalid integer: $token\n" unless $token =~ /\A[+-]?\d+\z/;
        push @numbers, 0 + $token;
    }
}
die "No numbers supplied\n" unless @numbers;
my ($min, $max, $sum) = ($numbers[0], $numbers[0], 0);
for my $number (@numbers) {
    $min = $number if $number < $min;
    $max = $number if $number > $max;
    $sum += $number;
}
printf "count: %d\nmin: %d\nmax: %d\nmean: %.2f\n",
       scalar(@numbers), $min, $max, $sum / @numbers;
