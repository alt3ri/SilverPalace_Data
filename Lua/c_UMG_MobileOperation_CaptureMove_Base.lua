local c_UMG_MobileOperation_CaptureMove_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_MobileOperation_CaptureMove_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    WidgetSwitcher_Button_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32
  }
  _SP.Logger.LogWarn("c_UMG_MobileOperation_CaptureMove_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_MobileOperation_CaptureMove_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_MobileOperation_CaptureMove_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_MobileOperation_CaptureMove_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_MobileOperation_CaptureMove_Base:OnShow Please override this function on Controller")
end

function c_UMG_MobileOperation_CaptureMove_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_MobileOperation_CaptureMove_Base:OnHidden Please override this function on Controller")
end

function c_UMG_MobileOperation_CaptureMove_Base:BindEvent_SPButton_Up_OnPressed()
  _SP.Logger.LogWarn("c_UMG_MobileOperation_CaptureMove_Base:BindEvent_SPButton_Up_OnPressed Please override this function on Controller")
end

function c_UMG_MobileOperation_CaptureMove_Base:BindEvent_SPButton_Up_OnReleased()
  _SP.Logger.LogWarn("c_UMG_MobileOperation_CaptureMove_Base:BindEvent_SPButton_Up_OnReleased Please override this function on Controller")
end

function c_UMG_MobileOperation_CaptureMove_Base:BindEvent_SPButton_Down_OnPressed()
  _SP.Logger.LogWarn("c_UMG_MobileOperation_CaptureMove_Base:BindEvent_SPButton_Down_OnPressed Please override this function on Controller")
end

function c_UMG_MobileOperation_CaptureMove_Base:BindEvent_SPButton_Down_OnReleased()
  _SP.Logger.LogWarn("c_UMG_MobileOperation_CaptureMove_Base:BindEvent_SPButton_Down_OnReleased Please override this function on Controller")
end

return c_UMG_MobileOperation_CaptureMove_Base
