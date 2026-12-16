package com.hexaware;

public class NameStack {
    private static int top = -1;
    private static String[] nameStack = new String[5];

    public static boolean isEmpty() {
        return top == -1;
    }

    public static boolean isFull() {
        return top == nameStack.length - 1;
    }

    public static void push(String name) {
        if (!isFull()) {
            nameStack[++top] = name;
        } else {
            System.out.println("Stack Overflow");
        }
    }

    public static String pop() {
        if (!isEmpty()) {
            return nameStack[top--];
        } else {
            return "Stack Underflow";
        }
    }

    public static void main(String[] args) {
        push("Anu");
        push("Ravi");
        push("Meena");
        push("John");

        System.out.println("Reverse Order:");
        for (int i = 0; i < 4; i++) {
            System.out.println(pop());
        }
    }
}
