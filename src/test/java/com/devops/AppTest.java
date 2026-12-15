package com.devops;

import org.junit.jupiter.api.Test;

import static org.junit.jupiter.api.Assertions.assertEquals;

class AppTest {

    @Test
    void additionTest() {
        int result = App.add(10, 20);

        assertEquals(30, result);
    }

    @Test
    void additionWithNegativeNumbersTest() {
        int result = App.add(-10, -20);

        assertEquals(-30, result);
    }

    @Test
    void additionWithZeroTest() {
        int result = App.add(10, 0);

        assertEquals(10, result);
    }
}