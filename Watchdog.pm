package Watchdog;
use strict;
use warnings;
use Encode qw(encode_utf8);
use HTTP::Tiny;
use JSON::PP qw(encode_json);

sub payload {
    my ($site, $name, $path, $props) = @_;
    $props //= {};
    die "Invalid event\n" unless $site =~ /\S/ && $name =~ /\S/
        && length(encode_utf8($name)) <= 80 && length(encode_utf8($path)) <= 1024
        && $path =~ m{\A/} && $path !~ /[?#]/ && "$name$path" !~ /\p{Cc}/
        && ref($props) eq 'HASH' && length(encode_json($props)) <= 2048;
    my $body = encode_json({site => $site, events => [
        {name => $name, path => $path, props => $props}
    ]});
    die "Batch too large\n" if length($body) > 32768;
    return $body;
}

sub send_event {
    my ($url, @event) = @_;
    die "Invalid endpoint\n" unless $url =~ m{\Ahttps://[^/?#@\s]+(?:/[^?#\s]*)?\z};
    my $http = HTTP::Tiny->new(verify_SSL => 1, timeout => 10, max_redirect => 0,
                               agent => 'WatchdogPerl/1');
    my $response = $http->post($url, {
        headers => {'content-type' => 'text/plain;charset=UTF-8'},
        content => payload(@event)
    });
    die "Delivery unknown\n" if $response->{status} == 599;
    return $response->{status};
}
1;
