local c_UMG_WP_AdventurePanel_V2_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_WP_AdventurePanel_V2_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Vis_Arrow = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Handle_Key_UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Handle_Key_Text_InputPrompt_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Handle_Key_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  _SP.Logger.LogWarn("c_UMG_WP_AdventurePanel_V2_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_WP_AdventurePanel_V2_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_WP_AdventurePanel_V2_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_WP_AdventurePanel_V2_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_WP_AdventurePanel_V2_Base:OnShow Please override this function on Controller")
end

function c_UMG_WP_AdventurePanel_V2_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_WP_AdventurePanel_V2_Base:OnHidden Please override this function on Controller")
end

function c_UMG_WP_AdventurePanel_V2_Base:BindEvent_Btn_Click_OnClicked()
  _SP.Logger.LogWarn("c_UMG_WP_AdventurePanel_V2_Base:BindEvent_Btn_Click_OnClicked Please override this function on Controller")
end

return c_UMG_WP_AdventurePanel_V2_Base
