package com.mycompany.app;

import org.apache.commons.numbers.core.DD;

/**
 * Hello world!
 */
public class App {

    private static final String MESSAGE = "Hello World!";

    public App() {}

    public static void main(String[] args) {
        if (args.length == 1 && "--show-parts".equals(args[0])) {
            System.out.println(labeledParts());
        } else {
            System.out.println(MESSAGE);
        }
    }

    static String labeledParts() {
        return DD.ofProduct(0.1, 10).toLabeledString();
    }

    public String getMessage() {
        return MESSAGE;
    }
}
