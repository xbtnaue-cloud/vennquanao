package model;

public class SanPham {

    private int id;
    private String ten;
    private double gia;
    private String hinhanh;

    public SanPham(){}

    public SanPham(int id,String ten,double gia,String hinhanh){
        this.id=id;
        this.ten=ten;
        this.gia=gia;
        this.hinhanh=hinhanh;
    }

    public int getId(){ return id; }
    public String getTen(){ return ten; }
    public double getGia(){ return gia; }
    public String getHinhanh(){ return hinhanh; }

    public void setId(int id){ this.id=id; }
    public void setTen(String ten){ this.ten=ten; }
    public void setGia(double gia){ this.gia=gia; }
    public void setHinhanh(String hinhanh){ this.hinhanh=hinhanh; }

}