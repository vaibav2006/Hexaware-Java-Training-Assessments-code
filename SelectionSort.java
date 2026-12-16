package com.hexaware;

import java.util.Arrays;

public class SelectionSort {

    public static void selectionSort(int[] a) {
        int n = a.length;
        for (int i = 0; i <= n - 2; i++) {
            int min_index = i;
            for (int j = i + 1; j <= n - 1; j++) {
                if (a[j] < a[min_index]) {
                    min_index = j;
                }
            }
            int temp = a[i];
            a[i] = a[min_index];
            a[min_index] = temp;
        }
        System.out.println(Arrays.toString(a));
    }

    public static void main(String[] args) {
        int[] arr = {42, 17, 35, 8, 26};
        selectionSort(arr);
    }
}
