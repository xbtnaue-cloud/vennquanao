package controller;

import dao.SanPhamDAO;
import model.SanPham;

import javax.servlet.*;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

import java.io.IOException;
import java.util.*;

@WebServlet("/sanpham")
public class SanPhamServlet extends HttpServlet {
	private static final long serialVersionUID = 1L;
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        SanPhamDAO dao = new SanPhamDAO();

        List<SanPham> list = dao.getAll();

        request.setAttribute("listSanPham", list);

        request.getRequestDispatcher("admin/quanlysanpham.jsp").forward(request,response);
    }

}