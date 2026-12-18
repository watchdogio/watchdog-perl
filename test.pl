use strict;
use warnings;
use utf8;
use Test::More;
use JSON::PP qw(decode_json);
use Watchdog;

my $event = decode_json(Watchdog::payload('wd_demo', 'Buy', '/shop', {size => 'S'}));
is($event->{site}, 'wd_demo');
is($event->{events}[0]{props}{size}, 'S');
for my $name (' ', 'é' x 41, "Buy\n") {
    eval { Watchdog::payload('wd_demo', $name, '/') };
    ok($@);
}
done_testing();
