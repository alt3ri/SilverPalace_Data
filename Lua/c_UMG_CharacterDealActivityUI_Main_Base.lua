local c_UMG_CharacterDealActivityUI_Main_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_CharacterDealActivityUI_Main_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Text_Claim = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Owned = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Button_Short_Black_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Button_Short_Gold_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Title = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Subtitle = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_CD = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_Identity = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_NameTitle = _SP.CommonDefine.WidgetLuaBindingType.FText,
    SwitcherIndex = _SP.CommonDefine.WidgetLuaBindingType.int32
  }
  _SP.Logger.LogWarn("c_UMG_CharacterDealActivityUI_Main_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_CharacterDealActivityUI_Main_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_CharacterDealActivityUI_Main_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_CharacterDealActivityUI_Main_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_CharacterDealActivityUI_Main_Base:OnShow Please override this function on Controller")
end

function c_UMG_CharacterDealActivityUI_Main_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_CharacterDealActivityUI_Main_Base:OnHidden Please override this function on Controller")
end

return c_UMG_CharacterDealActivityUI_Main_Base
