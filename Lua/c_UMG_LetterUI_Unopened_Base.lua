local c_UMG_LetterUI_Unopened_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_LetterUI_Unopened_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    SW_State_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_Common_EmptyPlaceHolder_TextBlock_NoItemTips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_LetterUI_Unopened_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_LetterUI_Unopened_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_LetterUI_Unopened_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_LetterUI_Unopened_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_LetterUI_Unopened_Base:OnShow Please override this function on Controller")
end

function c_UMG_LetterUI_Unopened_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_LetterUI_Unopened_Base:OnHidden Please override this function on Controller")
end

function c_UMG_LetterUI_Unopened_Base:BindEvent_UniFallView_BP_OnEntryInitialized()
  _SP.Logger.LogWarn("c_UMG_LetterUI_Unopened_Base:BindEvent_UniFallView_BP_OnEntryInitialized Please override this function on Controller")
end

function c_UMG_LetterUI_Unopened_Base:BindEvent_UniFallView_BP_OnEntryReleased()
  _SP.Logger.LogWarn("c_UMG_LetterUI_Unopened_Base:BindEvent_UniFallView_BP_OnEntryReleased Please override this function on Controller")
end

return c_UMG_LetterUI_Unopened_Base
