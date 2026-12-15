local c_UMG_SkinMysteryBox_MoviePlayer_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_SkinMysteryBox_MoviePlayer_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    ProgressBar_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Btn_Img_Icon_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture
  }
  _SP.Logger.LogWarn("c_UMG_SkinMysteryBox_MoviePlayer_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_SkinMysteryBox_MoviePlayer_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_SkinMysteryBox_MoviePlayer_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_SkinMysteryBox_MoviePlayer_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_SkinMysteryBox_MoviePlayer_Base:OnShow Please override this function on Controller")
end

function c_UMG_SkinMysteryBox_MoviePlayer_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_SkinMysteryBox_MoviePlayer_Base:OnHidden Please override this function on Controller")
end

function c_UMG_SkinMysteryBox_MoviePlayer_Base:BindEvent_Slider_OnValueChanged()
  _SP.Logger.LogWarn("c_UMG_SkinMysteryBox_MoviePlayer_Base:BindEvent_Slider_OnValueChanged Please override this function on Controller")
end

function c_UMG_SkinMysteryBox_MoviePlayer_Base:BindEvent_UMG_Btn_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_SkinMysteryBox_MoviePlayer_Base:BindEvent_UMG_Btn_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_SkinMysteryBox_MoviePlayer_Base:BindEvent_UMG_Btn_Close_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_SkinMysteryBox_MoviePlayer_Base:BindEvent_UMG_Btn_Close_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_SkinMysteryBox_MoviePlayer_Base:BindEvent_Slider_OnMouseCaptureBegin()
  _SP.Logger.LogWarn("c_UMG_SkinMysteryBox_MoviePlayer_Base:BindEvent_Slider_OnMouseCaptureBegin Please override this function on Controller")
end

function c_UMG_SkinMysteryBox_MoviePlayer_Base:BindEvent_Slider_OnMouseCaptureEnd()
  _SP.Logger.LogWarn("c_UMG_SkinMysteryBox_MoviePlayer_Base:BindEvent_Slider_OnMouseCaptureEnd Please override this function on Controller")
end

function c_UMG_SkinMysteryBox_MoviePlayer_Base:BindEvent_Slider_OnControllerCaptureBegin()
  _SP.Logger.LogWarn("c_UMG_SkinMysteryBox_MoviePlayer_Base:BindEvent_Slider_OnControllerCaptureBegin Please override this function on Controller")
end

function c_UMG_SkinMysteryBox_MoviePlayer_Base:BindEvent_Slider_OnControllerCaptureEnd()
  _SP.Logger.LogWarn("c_UMG_SkinMysteryBox_MoviePlayer_Base:BindEvent_Slider_OnControllerCaptureEnd Please override this function on Controller")
end

return c_UMG_SkinMysteryBox_MoviePlayer_Base
