package com.medical.common.base;

import lombok.Data;

@Data
public class UserData {
    private String encryptedIdCard;
    private String decryptedIdCard;
    private String phoneNumber;
    private String name;
    private String unit;
    private String union;
    private String auth;


    public UserData(String unit, String union, String name, String encryptedIdCard,String auth, String phone) {
        this.unit = unit;
        this.union = union;
        this.auth = auth;
        this.encryptedIdCard = encryptedIdCard;
        this.phoneNumber = phone;
        this.name = name;
    }

    public UserData(String encryptedIdCard, String phoneNumber, String name) {
        this.encryptedIdCard = encryptedIdCard;
        this.phoneNumber = phoneNumber;
        this.name = name;
    }

    public UserData(String name, String unit, String phone, String auth, String encryptedId) {
        this.name = name;
        this.unit = unit;
        this.phoneNumber = phone;
        this.auth = auth;
        this.encryptedIdCard = encryptedId;
    }
}