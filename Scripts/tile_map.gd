
@tool
extends TileMapLayer

@export_tool_button("Export Map as PNG")
var export_button: Callable = export_map
func export_map():
	var bounds = get_used_rect()
	var tile_size = tile_set.tile_size
	var image_size = bounds.size * tile_size
	
	if image_size.x <= 0 or image_size.y <= 0:
		return
	
	var image = Image.create(
		image_size.x,
		image_size.y,
		false,
		Image.FORMAT_RGBA8
	)
	
	image.fill(Color.TRANSPARENT)
	
	for cell in get_used_cells():
		var source = tile_set.get_source(
			get_cell_source_id(cell)
		) as TileSetAtlasSource
		
		if source == null:
			continue
		
		var atlas_coords = get_cell_atlas_coords(cell)
		var region = source.get_tile_texture_region(atlas_coords)
		var texture_image = source.texture.get_image()
		texture_image.convert(Image.FORMAT_RGBA8)
		
		var destination = (cell - bounds.position) * tile_size
		
		image.blit_rect(texture_image, region, destination)
	
	image.save_png("res://map_export.png")
	print("Map exported!")
