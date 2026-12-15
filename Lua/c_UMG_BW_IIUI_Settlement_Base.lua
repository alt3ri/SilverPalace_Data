local c_UMG_BW_IIUI_Settlement_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_BW_IIUI_Settlement_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Btn_Continue_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Exit_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TextBlock_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Continue_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  _SP.Logger.LogWarn("c_UMG_BW_IIUI_Settlement_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_BW_IIUI_Settlement_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_BW_IIUI_Settlement_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_BW_IIUI_Settlement_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_BW_IIUI_Settlement_Base:OnShow Please override this function on Controller")
end

function c_UMG_BW_IIUI_Settlement_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_BW_IIUI_Settlement_Base:OnHidden Please override this function on Controller")
end

function c_UMG_BW_IIUI_Settlement_Base:BindEvent_Btn_Continue_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_BW_IIUI_Settlement_Base:BindEvent_Btn_Continue_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_BW_IIUI_Settlement_Base:BindEvent_Btn_Exit_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_BW_IIUI_Settlement_Base:BindEvent_Btn_Exit_ButtonClickedEvent Please override this function on Controller")
end

return c_UMG_BW_IIUI_Settlement_Base
