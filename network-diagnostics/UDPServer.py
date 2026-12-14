"""Simple UDP echo server for local socket connectivity testing."""

from socket import AF_INET, SOCK_DGRAM, socket

SERVER_PORT = 12000


def main():
    with socket(AF_INET, SOCK_DGRAM) as server_socket:
        server_socket.bind(("127.0.0.1", SERVER_PORT))
        print(f"UDP server listening on 127.0.0.1:{SERVER_PORT}")
        while True:
            message, client_addr = server_socket.recvfrom(2048)
            print("From Client:", client_addr, message.decode("utf-8"))
            server_socket.sendto(message, client_addr)


if __name__ == "__main__":
    main()
