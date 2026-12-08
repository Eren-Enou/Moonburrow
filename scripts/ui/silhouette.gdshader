shader_type canvas_item;
render_mode unshaded;

uniform vec4 silhouette_color : source_color = vec4(0.384314, 0.317647, 0.435294, 1.0);

void fragment() {
	// COLOR.a already contains texture coverage and inherited CanvasItem alpha.
	// Keep the outline while hiding fur, markings, eyes and accessories' colors.
	COLOR = vec4(silhouette_color.rgb, COLOR.a * silhouette_color.a);
}
