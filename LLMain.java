package com.hexaware;

public class LLMain {
	public static void main(String[] args) {
		System.out.println("Insert at Beginning");
		insertfirst.insertAtFirst(110);
		insertfirst.insertAtFirst(112);
		insertfirst.insertAtFirst(115);
		insertfirst.display();
		System.out.println("Insert at Last");
		insertfirst.insertAtLast(118);
		insertfirst.insertAtLast(120);
		insertfirst.display();
		System.out.println("Contains 115:");
		System.out.println(insertfirst.contains(115));
		System.out.println("Contains 130:");
		System.out.println(insertfirst.contains(130));
		
	}
	
}
