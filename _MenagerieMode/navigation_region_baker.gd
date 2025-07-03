extends Node2D
func bakeAllRegions():
	for child in get_children():
		if child is NavigationRegion2D:
			child.bake_navigation_polygon()
