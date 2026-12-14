"""Simple TCP echo client for local socket connectivity testing."""

from socket import AF_INET, SOCK_STREAM, socket

SERVER_HOST = "127.0.0.1"
SERVER_PORT = 12000


def main():
    with socket(AF_INET, SOCK_STREAM) as client_socket:
        client_socket.connect((SERVER_HOST, SERVER_PORT))
        while True:
            message = input("Input sentence (or 'quit' to exit): ")
            if message.lower() == "quit":
                break
            client_socket.sendall(message.encode("utf-8"))
            reply = client_socket.recv(1024)
            if not reply:
                break
            print("From Server:", reply.decode("utf-8"))


if __name__ == "__main__":
    main()
