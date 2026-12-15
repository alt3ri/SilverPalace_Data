local SM_Common_ItemUse = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_ItemUse.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_ItemUse/SMC_Common_ItemUse"):New()
SM_Common_ItemUse.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_ItemUse/SL_Common_ItemUse"):New()

function SM_Common_ItemUse:OnInitialize(MainModuleConfig)
end

function SM_Common_ItemUse:OnUnInitialize()
  self.TempTablePool = nil
  self.PlayerDetailDataModule = nil
  self.ItemTableReader = nil
  self.PopupModule = nil
  self.OutsideBuffModule = nil
end

function SM_Common_ItemUse:NeedAutoTickSystem()
  return true
end

function SM_Common_ItemUse:GetPlayerDetailDataModule()
  if self.PlayerDetailDataModule == nil then
    self.PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  end
  return self.PlayerDetailDataModule
end

function SM_Common_ItemUse:GetItemTableReader()
  if self.ItemTableReader == nil then
    self.ItemTableReader = self:GetOtherSubModule("ItemTableReader")
  end
  return self.ItemTableReader
end

function SM_Common_ItemUse:GetPopupModule()
  if self.PopupModule == nil then
    self.PopupModule = self:GetOtherSubModule("Popup")
  end
  return self.PopupModule
end

function SM_Common_ItemUse:GetOutsideBuffModule()
  if self.OutsideBuffModule == nil then
    self.OutsideBuffModule = self:GetOtherSubModule("OutsideBuff")
  end
  return self.OutsideBuffModule
end

function SM_Common_ItemUse:GetTempTablePool()
  if self.TempTablePool == nil then
    self.TempTablePool = require("Util/BusinessUtil/TempTablePool").New("ItemUse")
  end
  return self.TempTablePool
end

function SM_Common_ItemUse:BuildBusinessFlow(name)
  local flow = require("Util/BusinessUtil/BusinessFlow").New(name, self:GetTempTablePool())
  flow:EnableVerboseLog(self:GetEnableDebug())
  return flow
end

return SM_Common_ItemUse
