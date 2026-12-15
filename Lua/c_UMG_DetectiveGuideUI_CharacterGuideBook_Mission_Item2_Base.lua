local c_UMG_DetectiveGuideUI_CharacterGuideBook_Mission_Item2_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_DetectiveGuideUI_CharacterGuideBook_Mission_Item2_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_DetectiveGuideUI_CharacterGuideBook_Mission_Item2_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_DetectiveGuideUI_CharacterGuideBook_Mission_Item2_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_DetectiveGuideUI_CharacterGuideBook_Mission_Item2_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_DetectiveGuideUI_CharacterGuideBook_Mission_Item2_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_DetectiveGuideUI_CharacterGuideBook_Mission_Item2_Base:OnShow Please override this function on Controller")
end

function c_UMG_DetectiveGuideUI_CharacterGuideBook_Mission_Item2_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_DetectiveGuideUI_CharacterGuideBook_Mission_Item2_Base:OnHidden Please override this function on Controller")
end

return c_UMG_DetectiveGuideUI_CharacterGuideBook_Mission_Item2_Base
