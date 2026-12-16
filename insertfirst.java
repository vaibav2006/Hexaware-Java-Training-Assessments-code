package com.hexaware;

public class insertfirst {
    static Node head = null;

    public static Node createNode(int data) {
        return new Node(data, null);
    }

    public static void insertAtFirst(int data) {
    	Node n=createNode(data);
        if (head == null) {
            head = n;
        } else {
            n.next = head;
            head = n;
        }
    }
    public static void insertAtLast(int data) {
        Node n = createNode(data);
        if (head == null) {
            head = n;
            return;
        }
        Node temp = head;
        while (temp.next != null) {
            temp = temp.next;
        }
        temp.next = n;
    }
    public static boolean contains(int key) {
        Node temp = head;
        while (temp != null) {
            if (temp.data == key) {
                return true;
            }
            temp = temp.next;
        }
        return false;
    }
    public static void display() {
        Node temp = head;
        if (temp == null) {
            System.out.println("List is empty");
            return;
        }
        
        while (temp != null) {
            System.out.print(temp.data + " -> ");
            temp = temp.next;
        }
        System.out.println("null");
    }
}
