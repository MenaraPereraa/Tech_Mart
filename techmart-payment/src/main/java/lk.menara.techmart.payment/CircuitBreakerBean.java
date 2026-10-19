package lk.menara.techmart.payment;


import jakarta.annotation.PostConstruct;
import jakarta.ejb.Lock;
import jakarta.ejb.LockType;
import jakarta.ejb.Singleton;
import jakarta.ejb.Startup;

@Singleton
@Startup
public class CircuitBreakerBean {

    private static final int FAILURE_THRESHOLD = 5;

    private static final long RESET_TIMEOUT_MS = 30_000;

    public  enum State {
        CLOSED, OPEN, HALF_OPEN
    }

    private State state;
    private  int failureCount;
    private long lastFailedTime;

    @PostConstruct
    public void init() {
        state = State.CLOSED;
        failureCount=0;
        lastFailedTime = 0;
        System.out.println("CircuitBreakerBean Initialized - state: CLOSED");
    }

    @Lock(LockType.WRITE)
    public  boolean isOpen() {
        if(state == State.OPEN){
            long now = System.currentTimeMillis();
            if(now - lastFailedTime >= RESET_TIMEOUT_MS){
                state = State.HALF_OPEN;
                System.out.println("CircuitBreakerBean: OPEN -> HALF_OPEN");
                return  false;
            }

            return  true;

        }

        return false;
    }

    @Lock(LockType.WRITE)
    public void recordFailure(){
        failureCount ++;
        lastFailedTime = System.currentTimeMillis();
        System.out.println("CircuitBreakerBean: recordFailure - count -> " + failureCount);

        if(failureCount >= FAILURE_THRESHOLD){
            state= State.OPEN;
            System.out.println("CircuitBreakerBean: CLOSED → OPEN (threshold reached: "
                    + FAILURE_THRESHOLD + " failures)");
        }
    }

    @Lock(LockType.WRITE)
    public void recordSuccess() {
        if(state == State.HALF_OPEN){
            System.out.println("CircuitBreakerBean: HALF_OPEN-> CLOSED(recover confirmed)");
        }

        state = State.CLOSED;
        failureCount=0;
        lastFailedTime = 0;

    }

    @Lock(LockType.WRITE)
    public void reset() {
        state = State.CLOSED;
        failureCount = 0;
        lastFailedTime = 0;
        System.out.println("CircuitBreakerBean: manually reset to CLOSED");
    }

    @Lock(LockType.READ)
    public State getState() {
        return state;
    }

    @Lock(LockType.READ)
    public int getFailureCount() {
        return failureCount;
    }

    @Lock(LockType.READ)
    public String getStateLabel() {
        return state.name();
    }
}
