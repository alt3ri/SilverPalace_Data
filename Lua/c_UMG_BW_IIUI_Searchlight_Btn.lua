local c_UMG_BW_IIUI_Searchlight_Btn = _SP.MakeClass("Module/CommonSubModule/SubModule_MobileOperation/Button/c_UMG_MobileOperation_JoystickButton_Base")

function c_UMG_BW_IIUI_Searchlight_Btn:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {}
  self:OnInitialize_Base()
end

function c_UMG_BW_IIUI_Searchlight_Btn:OnUnInitialize()
  self:OnUnInitialize_Base()
end

function c_UMG_BW_IIUI_Searchlight_Btn:OnTouchedStart()
  self:SetShowSkillsButton(true)
end

function c_UMG_BW_IIUI_Searchlight_Btn:OnTouchedEnd()
  self:SetShowSkillsButton(false)
end

return c_UMG_BW_IIUI_Searchlight_Btn
