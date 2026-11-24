package require tjson 1.0.30

# Capture the request target and form data from the SDK's real HTTP transport.
proc capture {ch peer port} {
    try {
        chan configure $ch -translation crlf -encoding ascii
        lassign [split [gets $ch]] verb path
        set length 0
        set key ""
        while {[gets $ch line]>0} {
            regexp -nocase {^Content-Length: ([0-9]+)} $line -> length
            regexp -nocase {^Idempotency-Key: (.+)} $line -> key
        }
        chan configure $ch -translation binary
        set body [read $ch $length]
        set bytes [encoding convertto utf-8 [::tjson::typed_to_json [list M [dict create \
            verb [list S $verb] path [list S $path] body [list S $body] key [list S $key]]]]]
        puts -nonewline $ch "HTTP/1.1 200 OK\r\nConnection: close\r\nContent-Type: application/json\r\nContent-Length: [string length $bytes]\r\n\r\n$bytes"
    } finally {close $ch}
}
set listener [socket -server capture -myaddr 127.0.0.1 0]
puts [lindex [chan configure $listener -sockname] 2]
flush stdout
fileevent stdin readable {if {[eof stdin] || [gets stdin]<0} {exit}}
vwait forever
