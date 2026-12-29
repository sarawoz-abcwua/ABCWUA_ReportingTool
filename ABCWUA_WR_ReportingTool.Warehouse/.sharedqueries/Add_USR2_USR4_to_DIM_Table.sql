-- Check and insert UID 156
IF NOT EXISTS (SELECT 1 FROM ABCWUA_WR_RT.Totalizer_Dim_Table WHERE UID = 156)
BEGIN
    INSERT INTO ABCWUA_WR_RT.Totalizer_Dim_Table (UID, Totalizer_ID, Descr, Type, SubType)
    VALUES (156, 'ADOPSTOT', 'NA', 'ASR - Recharge', 'ASR USR-2 Recharge');
END

-- Check and insert UID 157
IF NOT EXISTS (SELECT 1 FROM ABCWUA_WR_RT.Totalizer_Dim_Table WHERE UID = 157)
BEGIN
    INSERT INTO ABCWUA_WR_RT.Totalizer_Dim_Table (UID, Totalizer_ID, Descr, Type, SubType)
    VALUES (157, 'ASRW1ETOT', 'NA', 'ASR - Recovery', 'ASR USR-4 Recovery');
END

-- Check and insert UID 158
IF NOT EXISTS (SELECT 1 FROM ABCWUA_WR_RT.Totalizer_Dim_Table WHERE UID = 158)
BEGIN
    INSERT INTO ABCWUA_WR_RT.Totalizer_Dim_Table (UID, Totalizer_ID, Descr, Type, SubType)
    VALUES (158, 'ASRW1ITOT', 'NA', 'ASR - Recharge', 'ASR USR-4 Recharge');
END

-- Check and insert UID 159
IF NOT EXISTS (SELECT 1 FROM ABCWUA_WR_RT.Totalizer_Dim_Table WHERE UID = 159)
BEGIN
    INSERT INTO ABCWUA_WR_RT.Totalizer_Dim_Table (UID, Totalizer_ID, Descr, Type, SubType)
    VALUES (159, 'VDSW1ITOT', 'NA', 'ASR - Recharge', 'ASR USR-4 Recharge');
END
