# A slow and careless road between two games: slowroad.py <listen> <to> <ms there and back> <percent lost>
import heapq, random, select, socket, sys, time
listen, to, ms, lost = (int(x) for x in sys.argv[1:5])
front = socket.socket(socket.AF_INET, socket.SOCK_DGRAM); front.bind(('127.0.0.1', listen))
backs, homes, queue, n = {}, {}, [], 0
while True:
    wait = max(0.0, queue[0][0] - time.monotonic()) if queue else 1.0
    for s in select.select([front] + list(homes), [], [], wait)[0]:
        try: data, who = s.recvfrom(65536)
        except OSError: continue
        if s is front:
            if who not in backs:
                b = socket.socket(socket.AF_INET, socket.SOCK_DGRAM); b.bind(('127.0.0.1', 0)); backs[who] = b; homes[b] = who
            out, goal = backs[who], ('127.0.0.1', to)
        else: out, goal = front, homes[s]
        if random.random() * 100 >= lost:
            n += 1; heapq.heappush(queue, (time.monotonic() + ms / 2000 * random.uniform(.8, 1.2), n, out, goal, data))
    while queue and queue[0][0] <= time.monotonic():
        _, _, out, goal, data = heapq.heappop(queue)
        try: out.sendto(data, goal)
        except OSError: pass
