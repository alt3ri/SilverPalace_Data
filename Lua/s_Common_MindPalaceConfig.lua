local s_Common_MindPalaceConfig = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_Common_MindPalaceConfig:OnConstruct()
  _SP.Logger.Log(string.format("s_Common_MindPalaceConfig:OnInitialize"))
  self.GlobalConfigTable = {}
  self.GlobalConfig = nil
  self.bTableEnabled = false
  self.GlobaConfigPath = _SP.DataManager.DBConfig.TableType.C_MindPalaceGlobalConfig
  self:InitDataTable()
end

function s_Common_MindPalaceConfig:OnInitialize()
end

function s_Common_MindPalaceConfig:OnUnInitialize()
  self.GlobalConfigTable = nil
  self.GlobalConfig = nil
  self.GlobaConfigPath = nil
  self.bTableEnabled = false
end

function s_Common_MindPalaceConfig:InitDataTable()
  _SP.DataManager:LoadTable(self.GlobaConfigPath, self, self.InitDataTableCallBack)
end

function s_Common_MindPalaceConfig:InitDataTableCallBack(TableName)
  _SP.Logger.Log(string.format("s_Common_MindPalaceConfig:InitDataTableCallBack"))
  self.GlobalConfigTable = _SP.DataManager:GetTable(self.GlobaConfigPath)
  self.GlobalConfig = self.GlobalConfigTable[1]
  self.bTableEnabled = true
end

function s_Common_MindPalaceConfig:GetMindPalaceMapID()
  _SP.Logger.Log(string.format("s_Common_MindPalaceConfig:GetMindPalaceMapID"))
  if self.bTableEnabled == false then
    self:InitDataTableCallBack()
  end
  if self.GlobalConfig == nil or nil == self.GlobalConfig.MapID then
    _SP.Logger.LogWarn(string.format("s_Common_MindPalaceConfig:GetMindPalaceMapID Invalid Global Config, Check MindPalaceGlobalConfig Excel"))
    return -1
  end
  if type(self.GlobalConfig.MapID) ~= "number" then
    _SP.Logger.LogWarn(string.format("s_Common_MindPalaceConfig:GetMindPalaceMapID Invalid Global Config MapID Type, Check MindPalaceGlobalConfig Excel"))
    return -1
  end
  return self.GlobalConfig.MapID
end

return s_Common_MindPalaceConfig
