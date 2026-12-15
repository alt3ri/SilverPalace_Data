local c_UMG_Balatro_UsageSelection_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Balatro_UsageSelection_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Text_SelectHint_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_SelectHint_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_HandCount_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Cancel_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Confirm_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Confirm_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Cancel_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Confirm_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_Balatro_UsageSelection_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_Balatro_UsageSelection_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_Balatro_UsageSelection_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_Balatro_UsageSelection_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_Balatro_UsageSelection_Base:OnShow Please override this function on Controller")
end

function c_UMG_Balatro_UsageSelection_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_Balatro_UsageSelection_Base:OnHidden Please override this function on Controller")
end

function c_UMG_Balatro_UsageSelection_Base:BindEvent_Btn_Cancel_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_Balatro_UsageSelection_Base:BindEvent_Btn_Cancel_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_Balatro_UsageSelection_Base:BindEvent_Btn_Confirm_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_Balatro_UsageSelection_Base:BindEvent_Btn_Confirm_ButtonClickedEvent Please override this function on Controller")
end

return c_UMG_Balatro_UsageSelection_Base
