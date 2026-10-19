package lk.menara.techmart.web;

import jakarta.enterprise.context.ApplicationScoped;
import jakarta.inject.Named;
import java.io.Serializable;
import java.util.HashMap;
import java.util.Map;

@Named("productImage")
@ApplicationScoped
public class ProductImageHelper implements Serializable {

    private final Map<String, String> imageMap = new HashMap<>();

    private static final String DEFAULT_IMAGE =
            "https://images.unsplash.com/photo-1518770660439-4636190af475?q=80&w=800&auto=format&fit=crop";

    public ProductImageHelper() {
        imageMap.put("laptop", "https://images.unsplash.com/photo-1541807084-5c52b6b3adef?q=80&w=387&auto=format&fit=crop&ixlib=rb-4.1.0");
        imageMap.put("smart phone", "https://images.unsplash.com/photo-1672413514634-4781b15fd89e?q=80&w=874&auto=format&fit=crop&ixlib=rb-4.1.0");
        imageMap.put("headphones", "https://plus.unsplash.com/premium_photo-1679513691474-73102089c117?q=80&w=813&auto=format&fit=crop&ixlib=rb-4.1.0");
        imageMap.put("keyboard", "https://images.unsplash.com/photo-1618384887929-16ec33fab9ef?q=80&w=580&auto=format&fit=crop&ixlib=rb-4.1.0");
        imageMap.put("mouse", "https://images.unsplash.com/photo-1527864550417-7fd91fc51a46?q=80&w=867&auto=format&fit=crop&ixlib=rb-4.1.0");
    }


    public Map<String, String> getUrl() {
        return new HashMap<String, String>() {
            @Override
            public String get(Object key) {
                if (key == null) return DEFAULT_IMAGE;

                String name = key.toString().toLowerCase();

                for (Map.Entry<String, String> entry : imageMap.entrySet()) {
                    if (name.contains(entry.getKey())) {
                        return entry.getValue();
                    }
                }
                return DEFAULT_IMAGE;
            }
        };
    }
}