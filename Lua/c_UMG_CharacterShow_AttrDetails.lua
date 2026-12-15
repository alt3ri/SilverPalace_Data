local c_UMG_CharacterShow_AttrDetails = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_CharacterShow_AttrDetails:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {}
end

function c_UMG_CharacterShow_AttrDetails:OnUnInitialize()
end

function c_UMG_CharacterShow_AttrDetails:OnShow()
end

function c_UMG_CharacterShow_AttrDetails:OnHidden()
end

function c_UMG_CharacterShow_AttrDetails:BindEvent_UMG_Common_Top_OnlyClose_UMG_Common_Btn_CloseGroup_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_CharacterShow_AttrDetails_Base:BindEvent_UMG_Common_Top_OnlyClose_UMG_Common_Btn_CloseGroup_ButtonClickedEvent Please override this function on Controller")
end

return c_UMG_CharacterShow_AttrDetails
