"""Simple UDP echo client for local socket connectivity testing."""

from socket import AF_INET, SOCK_DGRAM, socket

SERVER_HOST = "127.0.0.1"
SERVER_PORT = 12000


def main():
    with socket(AF_INET, SOCK_DGRAM) as client_socket:
        while True:
            message = input("Input sentence (or 'quit' to exit): ")
            if message.lower() == "quit":
                break
            client_socket.sendto(message.encode("utf-8"), (SERVER_HOST, SERVER_PORT))
            reply, _ = client_socket.recvfrom(2048)
            print("From Server:", reply.decode("utf-8"))


if __name__ == "__main__":
    main()
