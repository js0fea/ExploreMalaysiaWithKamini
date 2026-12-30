/*
 * To change this license header, choose License Headers in Project Properties.
 * To change this template file, choose Tools | Templates
 * and open the template in the editor.
 */
package dao;

import model.Admin;
import java.sql.*;

public class AdminDA {

    public Admin findByEmail(String email) throws SQLException {
        String sql = "SELECT * FROM ADMIN WHERE LOWER(EMAIL) = LOWER(?)";
        try (Connection c = DBConnection.getConnection();
             PreparedStatement ps = c.prepareStatement(sql)) {
            ps.setString(1, email.trim().toLowerCase());
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return new Admin(
                        rs.getString("ACCOUNT_ID"),
                        rs.getString("NAME"),
                        rs.getString("EMAIL"),
                        rs.getString("PHONE"),
                        rs.getString("PASSWORD")
                    );
                }
            }
        }
        return null;
    }
        /** ResetPasswordForm: saves a new password for the admin with this email. */
    public boolean updatePassword(String email, String newPassword) throws SQLException {
        String sql = "UPDATE ADMIN SET PASSWORD = ? WHERE LOWER(EMAIL) = LOWER(?)";
        try (Connection c = DBConnection.getConnection();
             PreparedStatement ps = c.prepareStatement(sql)) {
            ps.setString(1, newPassword);
            ps.setString(2, email.trim().toLowerCase());
            return ps.executeUpdate() > 0;
        }
    }
}
