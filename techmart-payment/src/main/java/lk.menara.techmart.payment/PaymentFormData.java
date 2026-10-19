package lk.menara.techmart.payment;

public class PaymentFormData {

    private final String merchantId;
    private final String orderId;
    private final String itemsDescription;
    private final double amount;
    private final String currency;
    private final String hash;
    private final String firstName;
    private final String lastName;
    private final String email;
    private final String phone;
    private final String address;
    private final String city;
    private final String payhereUrl;

    public PaymentFormData(String merchantId, String orderId, String itemsDescription,
                           double amount, String currency, String hash,
                           String firstName, String lastName, String email,
                           String phone, String address, String city, String payhereUrl) {
        this.merchantId = merchantId;
        this.orderId = orderId;
        this.itemsDescription = itemsDescription;
        this.amount = amount;
        this.currency = currency;
        this.hash = hash;
        this.firstName = firstName;
        this.lastName = lastName;
        this.email = email;
        this.phone = phone;
        this.address = address;
        this.city = city;
        this.payhereUrl = payhereUrl;
    }

    public String getMerchantId()       { return merchantId; }
    public String getOrderId()          { return orderId; }
    public String getItemsDescription() { return itemsDescription; }
    public double getAmount()           { return amount; }
    public String getCurrency()         { return currency; }
    public String getHash()             { return hash; }
    public String getFirstName()        { return firstName; }
    public String getLastName()         { return lastName; }
    public String getEmail()            { return email; }
    public String getPhone()            { return phone; }
    public String getAddress()          { return address; }
    public String getCity()             { return city; }
    public String getPayhereUrl()       { return payhereUrl; }
}