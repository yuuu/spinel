# The socket classes' open with a block (TCPSocket.open(host, port) { |s| },
# and TCPServer's, UDPSocket's, UNIXSocket's, UNIXServer's and Socket's):
# spliced by the parser for a program that calls one, and reached through
# the analysis' rewrite (desugar_socket_open_block) of
# `C.open(args) { |s| ... }` into `__sp_socket_open(C.new(args)) { |s| ... }`.
# As CRuby's IO.open: the block gets the socket, the socket is closed when
# the block ends however it ends (unless the block closed it), and the call
# answers the block's value.
def __sp_socket_open(sock)
  yield sock
ensure
  sock.close unless sock.closed?
end
