-- Combo cũ tồn 0; không trừ lại nguyên liệu lịch sử.
IF COL_LENGTH('dbo.Combo','SoLuongTon') IS NULL
BEGIN
 ALTER TABLE dbo.Combo ADD SoLuongTon INT NOT NULL CONSTRAINT DF_Combo_SoLuongTon DEFAULT (0) WITH VALUES;
 EXEC(N'ALTER TABLE dbo.Combo ADD CONSTRAINT CK_Combo_SoLuongTon CHECK(SoLuongTon>=0)');
END;
