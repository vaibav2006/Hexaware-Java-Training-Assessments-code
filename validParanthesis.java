package com.hexaware;

public class validParanthesis {
    private static int top = -1;
    private static char[] stack = new char[100];
    public static boolean isEmpty() {
        return top==-1;
    }

    public static void push(char c) {
        if (top<stack.length-1) {
            stack[++top]=c;
        }
    }

    public static char pop() {
        if (!isEmpty()) {
            return stack[top--];
        }
        return '\0';
    }
    public static boolean isValid(String s) {
        top = -1;
        for (int i = 0; i < s.length(); i++) {
            char c = s.charAt(i);
            if (c == '(' || c == '{' || c == '[') {
                push(c);
            } else if (c == ')' || c == '}' || c == ']') {
                if (isEmpty()) {
                    return false;
                }
                char open = pop();
                if ((c == ')' && open != '(') || (c == '}' && open != '{') || (c == ']' && open != '[')) {
                    return false;
                }
            }
        }
        return isEmpty();
    }
    public static void main(String[] args) {
        String test1 = "{[()]}";
        String test2 = "{[(])}";
        System.out.println(test1+ " -> " +isValid(test1));
        System.out.println(test2+ " -> " +isValid(test2));
    }
}
