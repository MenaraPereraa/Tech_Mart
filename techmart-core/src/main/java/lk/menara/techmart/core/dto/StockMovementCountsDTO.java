package lk.menara.techmart.core.dto;

import java.io.Serializable;

public class StockMovementCountsDTO implements Serializable {

    private long inCount;
    private long outCount;
    private long logCount;

    public long getInCount() { return inCount; }
    public void setInCount(long inCount) { this.inCount = inCount; }

    public long getOutCount() { return outCount; }
    public void setOutCount(long outCount) { this.outCount = outCount; }

    public long getLogCount() { return logCount; }
    public void setLogCount(long logCount) { this.logCount = logCount; }
}
