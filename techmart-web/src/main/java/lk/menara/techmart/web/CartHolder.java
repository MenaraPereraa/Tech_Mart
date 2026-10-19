package lk.menara.techmart.web;


import jakarta.ejb.EJB;
import jakarta.enterprise.context.SessionScoped;
import jakarta.inject.Named;
import lk.menara.techmart.ejb.bean.CartBean;


import java.io.Serializable;


@Named("cart")
@SessionScoped

public class CartHolder implements Serializable {

    @EJB
    private CartBean cartBean;

    public CartBean getCartBean() {

        return cartBean;

    }



}

