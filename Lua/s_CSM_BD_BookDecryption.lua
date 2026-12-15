local s_CSM_BD_BookDecryption = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_BD_BookDecryption:OnConstruct()
  self.OnBookDecryptionFinishDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
end

function s_CSM_BD_BookDecryption:OnInitialize()
end

function s_CSM_BD_BookDecryption:OnUnInitialize()
  self.FileID = 0
end

function s_CSM_BD_BookDecryption:StartBookDecryption(FileID)
  self.FileID = FileID
  local BookFileTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_BookFileTable)
  if BookFileTable and BookFileTable[FileID] then
    self.ParentSubModule:OpenWidget("UMG_BookDecryption_Main")
  else
    _SP.Logger.LogCfgError("C_BookFileTable", nil, nil, "C_BookFileTable is nil or FileID: %s cant find in table", tostring(FileID))
  end
end

function s_CSM_BD_BookDecryption:GetOcclusionType(OcclusionID)
  local BookOcclusionTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_BookOcclusionTable)
  if BookOcclusionTable and BookOcclusionTable[OcclusionID] then
    return BookOcclusionTable[OcclusionID].OcclusionType
  else
    _SP.Logger.LogCfgError("C_BookOcclusionTable", nil, nil, "C_BookOcclusionTable is nil or OcclusionID: %q cant find in table", OcclusionID)
  end
end

function s_CSM_BD_BookDecryption:GetToolInfo(ToolID)
  return _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_BookToolTable, ToolID)
end

function s_CSM_BD_BookDecryption:GetToolSet()
  local BookFileTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_BookFileTable)
  if BookFileTable and BookFileTable[self.FileID] then
    return BookFileTable[self.FileID].ToolID
  end
end

function s_CSM_BD_BookDecryption:GetFileInfo()
  return _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_BookFileTable, self.FileID)
end

return s_CSM_BD_BookDecryption
