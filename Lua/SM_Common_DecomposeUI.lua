local SM_Common_DecomposeUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_DecomposeUI.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_DecomposeUI/SMC_Common_DecomposeUI"):New()
SM_Common_DecomposeUI.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_DecomposeUI/SL_Common_DecomposeUI"):New()

function SM_Common_DecomposeUI:OnConstruct(MainModuleConfig)
end

function SM_Common_DecomposeUI:OnInitialize(MainModuleConfig)
  self.DecomposeUISystem = self:GetSubModuleSystem("DecomposeUI")
end

function SM_Common_DecomposeUI:OnUnInitialize()
end

function SM_Common_DecomposeUI:GetDecomposeUISystem()
  return self.DecomposeUISystem
end

function SM_Common_DecomposeUI:GetCurrentDecomposeItemsFromBag()
  return self.DecomposeUISystem:GetCurrentDecomposeItemsFromBag()
end

function SM_Common_DecomposeUI:SelectedAllItems()
  self.DecomposeUISystem:SelectedAllItems()
end

function SM_Common_DecomposeUI:UnSelectAllItems()
  self.DecomposeUISystem:UnSelectAllItems()
end

function SM_Common_DecomposeUI:TrySelectDecomposeItem(DecomposeType, DecomposeItem)
  return self.DecomposeUISystem:TrySelectDecomposeItem(DecomposeType, DecomposeItem)
end

function SM_Common_DecomposeUI:CalculateSelectedDecomposeResult()
  return self.DecomposeUISystem:CalculateSelectedDecomposeResult()
end

function SM_Common_DecomposeUI:ReqDecomposeSelectedItems()
  self.DecomposeUISystem:ReqDecomposeSelectedItems()
end

function SM_Common_DecomposeUI:RegisterOnSelectItemUpdate(LuaObject, Callback, ...)
  self.DecomposeUISystem:RegisterOnSelectItemUpdate(LuaObject, Callback, ...)
end

function SM_Common_DecomposeUI:UnRegisterOnSelectItemUpdate(BindID)
  self.DecomposeUISystem:UnRegisterOnSelectItemUpdate(BindID)
end

function SM_Common_DecomposeUI:UpdateFilterState(Filter)
  self.DecomposeUISystem:UpdateMotiveFilter(Filter)
end

function SM_Common_DecomposeUI:GetFilterState()
  return self.DecomposeUISystem:GetMotiveFilter()
end

return SM_Common_DecomposeUI
