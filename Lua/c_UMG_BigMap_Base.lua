local c_UMG_BigMap_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_BigMap_Base:OnInitialize()
  _SP.Logger.LogWarn("c_UMG_BigMap_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_BigMap_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_BigMap_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_BigMap_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_BigMap_Base:OnShow Please override this function on Controller")
end

function c_UMG_BigMap_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_BigMap_Base:OnHidden Please override this function on Controller")
end

function c_UMG_BigMap_Base:Btn_Close_OnButtonClicked()
  _SP.Logger.LogWarn("c_UMG_BigMap_Base:Btn_Close_OnButtonClicked Please override this function on Controller")
end

function c_UMG_BigMap_Base:Btn_Add_OnButtonClicked()
  _SP.Logger.LogWarn("c_UMG_BigMap_Base:Btn_Add_OnButtonClicked Please override this function on Controller")
end

function c_UMG_BigMap_Base:Btn_Minus_OnButtonClicked()
  _SP.Logger.LogWarn("c_UMG_BigMap_Base:Btn_Minus_OnButtonClicked Please override this function on Controller")
end

function c_UMG_BigMap_Base:Slider_Map_OnSliderValueChanged(fValue)
  _SP.Logger.LogWarn("c_UMG_BigMap_Base:Slider_Map_OnSliderValueChanged Please override this function on Controller")
end

function c_UMG_BigMap_Base:Map_Out_OnAnimationEnd()
  _SP.Logger.LogWarn("c_UMG_BigMap_Base:Map_Out_OnAnimationEnd Please override this function on Controller")
end

function c_UMG_BigMap_Base:Pop_Out_OnAnimationEnd()
  _SP.Logger.LogWarn("c_UMG_BigMap_Base:Pop_Out_OnAnimationEnd Please override this function on Controller")
end

function c_UMG_BigMap_Base:Pop_In_OnAnimationEnd()
  _SP.Logger.LogWarn("c_UMG_BigMap_Base:Pop_In_OnAnimationEnd Please override this function on Controller")
end

return c_UMG_BigMap_Base
