function normal(Shader, Base, Second, Detail)
	Shader:begin("null", "ui_compass_noise")
		:fog(false)
		:zb(false, false)
		:blend(true, blend.srcalpha, blend.invsrcalpha)
		:aref(false, 0)
end
