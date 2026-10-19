package lk.menara.techmart.core.websocket;

import jakarta.websocket.*;
import jakarta.websocket.server.ServerEndpoint;
import java.util.*;

@ServerEndpoint("/stock-updates")
public class StockWebSocket {
    private static Set<Session> sessions = Collections.synchronizedSet(new HashSet<>());

    @OnOpen public void onOpen(Session s) { sessions.add(s); }
    @OnClose public void onClose(Session s) { sessions.remove(s); }

    public static void sendStockUpdate(String message) {
        for (Session s : sessions) {
            if (s.isOpen()) s.getAsyncRemote().sendText(message);
        }
    }
}