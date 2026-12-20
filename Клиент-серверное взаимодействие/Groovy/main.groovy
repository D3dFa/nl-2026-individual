import java.net.InetAddress
import java.net.InetSocketAddress
import java.net.ServerSocket
import java.net.Socket

def host = InetAddress.getByName('127.0.0.1')
if (args.length == 2 && args[0] == 'server') {
    def server = new ServerSocket()
    try {
        server.bind(new InetSocketAddress(host, args[1].toInteger()))
        server.soTimeout = 30000
        println "READY ${server.localPort}"
        System.out.flush()
        def socket = server.accept()
        try {
            socket.soTimeout = 5000
            def reader = socket.inputStream.newReader('UTF-8')
            def writer = socket.outputStream.newWriter('UTF-8')
            def request = reader.readLine()
            def fields = request == null ? [] : request.trim().split(/\s+/)
            def result = 'ERROR'
            if (fields.size() == 2 && fields.every { it ==~ /[+-]?\d+/ }) {
                result = (new BigInteger(fields[0]) + new BigInteger(fields[1])).toString()
            }
            writer.write(result + '\n')
            writer.flush()
        } finally { socket.close() }
    } finally { server.close() }
} else if (args.length == 3 && args[0] == 'client') {
    def socket = new Socket()
    try {
        socket.connect(new InetSocketAddress(host, args[1].toInteger()), 5000)
        socket.soTimeout = 5000
        def writer = socket.outputStream.newWriter('UTF-8')
        writer.write(args[2] + '\n')
        writer.flush()
        println socket.inputStream.newReader('UTF-8').readLine()
    } finally { socket.close() }
} else {
    System.err.println('Usage: server PORT | client PORT "A B"')
    System.exit(1)
}
