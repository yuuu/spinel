# Addrinfo.tcp, .udp and .ip took the host as the address without resolving
# it: Addrinfo.tcp("localhost", 80) answered "localhost" for #ip_address and
# inspected as #<Addrinfo: localhost:80 TCP>. CRuby resolves the name as
# getaddrinfo answers it first and shows the name after the address. The
# address localhost resolves to first may be either loopback, so the lines
# below print what does not depend on which.
require "socket"

LOOPBACK = ["127.0.0.1", "::1"]

def show(a)
  puts LOOPBACK.include?(a.ip_address)
  puts a.ipv4? == (a.ip_address == "127.0.0.1")
  puts a.ipv6? == (a.ip_address == "::1")
  puts "#{a.ip?} #{a.ip_port} #{a.socktype} #{a.protocol}"
  puts a.inspect.sub(/\A#<Addrinfo: (\[::1\]|::1|127\.0\.0\.1)/, "#<Addrinfo: ADDR")
end

show Addrinfo.tcp("localhost", 80)
show Addrinfo.udp("localhost", 53)
show Addrinfo.ip("localhost")

# a host written otherwise than as the address it is is shown the same way
a = Addrinfo.tcp("127.1", 8080)
puts a.ip_address
p a

# a numeric one is the address, with nothing after it, and a port of 0 is
# not shown
p Addrinfo.tcp("127.0.0.1", 80)
p Addrinfo.tcp("127.0.0.1", 0)
p Addrinfo.udp("::1", 0)
p Addrinfo.ip("::1")
