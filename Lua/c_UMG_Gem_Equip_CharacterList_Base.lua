local c_UMG_Gem_Equip_CharacterList_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Gem_Equip_CharacterList_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    TeamName = _SP.CommonDefine.WidgetLuaBindingType.FText,
    RecommendGem = _SP.CommonDefine.WidgetLuaBindingType.FText,
    KeyTipsVisi = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Gem_NotSingleTmpInfoVisi = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Gem_NotTmpClickVisi = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Gem_NotTmpInfoVisi = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    RecommendBtnIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    HandleKey_LeftBtn_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    HandleKey_RightBtn_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    HandleKey_SelectCharacterBtn_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_Gem_Equip_CharacterList_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_Gem_Equip_CharacterList_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_Gem_Equip_CharacterList_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_Gem_Equip_CharacterList_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_Gem_Equip_CharacterList_Base:OnShow Please override this function on Controller")
end

function c_UMG_Gem_Equip_CharacterList_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_Gem_Equip_CharacterList_Base:OnHidden Please override this function on Controller")
end

function c_UMG_Gem_Equip_CharacterList_Base:BindEvent_Button_Left_OnClicked()
  _SP.Logger.LogWarn("c_UMG_Gem_Equip_CharacterList_Base:BindEvent_Button_Left_OnClicked Please override this function on Controller")
end

function c_UMG_Gem_Equip_CharacterList_Base:BindEvent_Button_Right_OnClicked()
  _SP.Logger.LogWarn("c_UMG_Gem_Equip_CharacterList_Base:BindEvent_Button_Right_OnClicked Please override this function on Controller")
end

function c_UMG_Gem_Equip_CharacterList_Base:BindEvent_Button_SelectCharacter_OnClicked()
  _SP.Logger.LogWarn("c_UMG_Gem_Equip_CharacterList_Base:BindEvent_Button_SelectCharacter_OnClicked Please override this function on Controller")
end

function c_UMG_Gem_Equip_CharacterList_Base:BindEvent_UMG_Common_Button_OneClickEquip_Button_OnClicked()
  _SP.Logger.LogWarn("c_UMG_Gem_Equip_CharacterList_Base:BindEvent_UMG_Common_Button_OneClickEquip_Button_OnClicked Please override this function on Controller")
end

function c_UMG_Gem_Equip_CharacterList_Base:BindEvent_UMG_Common_Button_OneClickEquip_Gray_Button_OnClicked()
  _SP.Logger.LogWarn("c_UMG_Gem_Equip_CharacterList_Base:BindEvent_UMG_Common_Button_OneClickEquip_Gray_Button_OnClicked Please override this function on Controller")
end

return c_UMG_Gem_Equip_CharacterList_Base
