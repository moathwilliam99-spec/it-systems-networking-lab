"""Simple TCP echo server for local socket connectivity testing."""

from socket import AF_INET, SO_REUSEADDR, SOCK_STREAM, SOL_SOCKET, socket

SERVER_PORT = 12000


def main():
    with socket(AF_INET, SOCK_STREAM) as server_socket:
        server_socket.setsockopt(SOL_SOCKET, SO_REUSEADDR, 1)
        server_socket.bind(("127.0.0.1", SERVER_PORT))
        server_socket.listen(1)
        print(f"TCP server listening on 127.0.0.1:{SERVER_PORT}")
        conn, addr = server_socket.accept()
        with conn:
            while True:
                data = conn.recv(1024)
                if not data:
                    break
                print("From Client:", addr, data.decode("utf-8"))
                conn.sendall(data)


if __name__ == "__main__":
    main()
