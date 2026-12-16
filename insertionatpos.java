package com.hexaware;

import java.util.Arrays;

public class insertionatpos {

	public static void main(String[] args) {
		int[] ar = new int[]{2, 3, 5, 7};
		int index = 2;
		int value = 6;
		insert(ar, index, value);
	}

	public static void insert(int[] ar, int index, int value) {
		ar = Arrays.copyOf(ar, ar.length + 1);
		for (int i=ar.length-1;i>=index+1;i--) {
			ar[i] = ar[i-1];
		}
		ar[index] = value;
		System.out.println(ar.length);
		System.out.println(Arrays.toString(ar));
	}
}
