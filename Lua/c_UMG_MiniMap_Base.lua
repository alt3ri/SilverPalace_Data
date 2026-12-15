local c_UMG_MiniMap_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_MiniMap_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Img_TimePointer_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Hero_Button_Track_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Pointer_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle
  }
  _SP.Logger.LogWarn("c_UMG_MiniMap_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_MiniMap_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_MiniMap_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_MiniMap_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_MiniMap_Base:OnShow Please override this function on Controller")
end

function c_UMG_MiniMap_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_MiniMap_Base:OnHidden Please override this function on Controller")
end

function c_UMG_MiniMap_Base:BindEvent_Button_MiniMap_OnClicked()
  _SP.Logger.LogWarn("c_UMG_MiniMap_Base:BindEvent_Button_MiniMap_OnClicked Please override this function on Controller")
end

function c_UMG_MiniMap_Base:BindEvent_Btn_Weather_OnReleased()
  _SP.Logger.LogWarn("c_UMG_MiniMap_Base:BindEvent_Btn_Weather_OnReleased Please override this function on Controller")
end

function c_UMG_MiniMap_Base:BindEvent_Btn_Weather_OnPressed()
  _SP.Logger.LogWarn("c_UMG_MiniMap_Base:BindEvent_Btn_Weather_OnPressed Please override this function on Controller")
end

function c_UMG_MiniMap_Base:BindEvent_Btn_Weather_OnClicked()
  _SP.Logger.LogWarn("c_UMG_MiniMap_Base:BindEvent_Btn_Weather_OnClicked Please override this function on Controller")
end

return c_UMG_MiniMap_Base
