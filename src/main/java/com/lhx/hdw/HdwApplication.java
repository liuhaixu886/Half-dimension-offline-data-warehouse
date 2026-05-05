package com.lhx.hdw;

import org.mybatis.spring.annotation.MapperScan;
import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;

@SpringBootApplication
@MapperScan("com.lhx.hdw.mapper")
public class HdwApplication {
    public static void main(String[] args) {
        SpringApplication.run(HdwApplication.class, args);
    }
}
