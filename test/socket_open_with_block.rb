# The socket classes' open with a block reached the private Kernel#open
# ("private method 'open' called for class TCPSocket"). As CRuby's IO.open,
# it gives the block the socket, closes it when the block ends, however it
# ends, and answers the block's value.
require "socket"
require "tmpdir"

server = TCPServer.open("127.0.0.1", 0) { |s| s }
p server.closed?

server = TCPServer.new("127.0.0.1", 0)
port = server.addr[1]

kept = nil
r = TCPSocket.open("127.0.0.1", port) do |s|
  peer = server.accept
  s.puts "ping"
  p peer.gets
  p s.class
  peer.close
  kept = s
  :done
end
p r
p kept.closed?

# keyword arguments go to new as given
r = TCPSocket.open("127.0.0.1", port, connect_timeout: 5) { |s| server.accept.close; s.class }
p r

# closed when the block raises, and the exception goes on
begin
  TCPSocket.open("127.0.0.1", port) do |s|
    server.accept.close
    kept = s
    raise "boom"
  end
rescue => e
  p [e.message, kept.closed?]
end

# a block that closed the socket itself
p(TCPSocket.open("127.0.0.1", port) { |s| server.accept.close; s.close; 1 })

# break and a method's return leave through the close too
r = TCPSocket.open("127.0.0.1", port) { |s| server.accept.close; kept = s; break :broke }
p [r, kept.closed?]

def first_line(port, server)
  TCPSocket.open("127.0.0.1", port) do |s|
    peer = server.accept
    peer.puts "hello"
    peer.close
    $sock = s
    return s.gets
  end
end
p first_line(port, server)
p $sock.closed?
server.close

p(TCPServer.open("127.0.0.1", 0) { |s| [s.class, s.addr[1] > 0] })
p(UDPSocket.open { |u| u.class })
p(Socket.open(Socket::AF_INET, Socket::SOCK_STREAM) { |s| s.class })

path = File.join(Dir.tmpdir, "spinel_socket_open_block_#{Process.pid}.sock")
UNIXServer.open(path) do |us|
  p(UNIXSocket.open(path) { |c| [c.class, us.class] })
end
File.delete(path)

# a block given as a Proc
show = proc { |u| u.class.name }
p UDPSocket.open(&show)
