local c_UMG_GuideUI_Highlight_Slot_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_GuideUI_Highlight_Slot_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    SizeBox_GuideUI_WidthOverride = _SP.CommonDefine.WidgetLuaBindingType.float,
    Switcher_GuideUI_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    SizeBox_GuideUI_HeightOverride = _SP.CommonDefine.WidgetLuaBindingType.float,
    CanvasPanel_Motion_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    SizeBox_GuideUI_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  _SP.Logger.LogWarn("c_UMG_GuideUI_Highlight_Slot_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_GuideUI_Highlight_Slot_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_GuideUI_Highlight_Slot_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_GuideUI_Highlight_Slot_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_GuideUI_Highlight_Slot_Base:OnShow Please override this function on Controller")
end

function c_UMG_GuideUI_Highlight_Slot_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_GuideUI_Highlight_Slot_Base:OnHidden Please override this function on Controller")
end

function c_UMG_GuideUI_Highlight_Slot_Base:BindEvent_Btn_HighLight_OnClicked()
  _SP.Logger.LogWarn("c_UMG_GuideUI_Highlight_Slot_Base:BindEvent_Btn_HighLight_OnClicked Please override this function on Controller")
end

return c_UMG_GuideUI_Highlight_Slot_Base
