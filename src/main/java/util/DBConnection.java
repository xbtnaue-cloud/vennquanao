package util;

import java.sql.Connection;
import java.sql.DriverManager;

public class DBConnection {
	// Trong DBConnection.java
	String url = "jdbc:mysql://localhost:3306/Vennshop"
	           + "?useUnicode=true&characterEncoding=UTF-8";
    public static Connection getConnection() {
        Connection conn = null;

        try {
            Class.forName("com.mysql.cj.jdbc.Driver");

            conn = DriverManager.getConnection(
                    "jdbc:mysql://localhost:3306/Vennshop?useUnicode=true&characterEncoding=UTF-8",
                    "root",
                    "MySQL123"
            );

        } catch (Exception e) {
            e.printStackTrace();
        }

        return conn;
    }
}