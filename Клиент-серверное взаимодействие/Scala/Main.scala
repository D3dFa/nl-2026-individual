import java.io.{BufferedReader, InputStreamReader}
import java.net.{InetAddress, InetSocketAddress, ServerSocket, URL, HttpURLConnection}
import java.nio.charset.StandardCharsets

object Main {
  def server(port: Int): Unit = {
    val server = new ServerSocket()
    try {
      server.bind(new InetSocketAddress(InetAddress.getByName("127.0.0.1"), port))
      server.setSoTimeout(30000)
      println("READY " + server.getLocalPort)
      Console.out.flush()
      val socket = server.accept()
      try {
        socket.setSoTimeout(5000)
        val reader = new BufferedReader(new InputStreamReader(socket.getInputStream, StandardCharsets.US_ASCII))
        val request = reader.readLine()
        var header = reader.readLine()
        while (header != null && header.nonEmpty) { header = reader.readLine() }
        val ok = request != null && request.startsWith("GET /health HTTP/")
        val status = if (ok) "200 OK" else "404 Not Found"
        val body = if (ok) "OK\n" else "NOT FOUND\n"
        val payload = body.getBytes(StandardCharsets.UTF_8)
        val head = "HTTP/1.1 " + status + "\r\n" +
          "Content-Type: text/plain; charset=utf-8\r\n" +
          "Content-Length: " + payload.length + "\r\nConnection: close\r\n\r\n"
        socket.getOutputStream.write(head.getBytes(StandardCharsets.US_ASCII))
        socket.getOutputStream.write(payload)
        socket.getOutputStream.flush()
      } finally socket.close()
    } finally server.close()
  }

  def client(port: Int): Unit = {
    val connection = new URL("http://127.0.0.1:" + port + "/health")
      .openConnection().asInstanceOf[HttpURLConnection]
    try {
      connection.setConnectTimeout(5000)
      connection.setReadTimeout(5000)
      val status = connection.getResponseCode
      require(status == 200, "Unexpected HTTP status: " + status)
      val source = scala.io.Source.fromInputStream(connection.getInputStream)(scala.io.Codec.UTF8)
      try print(source.mkString) finally source.close()
    } finally connection.disconnect()
  }

  def main(args: Array[String]): Unit = args.toList match {
    case "server" :: port :: Nil => server(port.toInt)
    case "client" :: port :: Nil => client(port.toInt)
    case _ => throw new IllegalArgumentException("Usage: Main server PORT | client PORT")
  }
}
