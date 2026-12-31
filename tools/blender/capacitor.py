"""Twin-bank ion capsule. Frame is the throwable and Slide the discharge shell."""
color('ceramic','dee3d5')
tube('ink',0,0,0,73,144,2,12,4)
tube('glow',0,0,0,76,35,2,12,2)
for s in [-1,1]:
    for z,r,h,m in [(23,82,9,'steel'),(47,78,37,'rubber'),(68,75,8,'glow'),(78,73,13,'edge'),(91,59,16,'steel'),(101,43,8,'ink'),(107,28,7,'glow')]:
        tube(m,0,0,z*s,r,h,2,12,1)
    for i in range(8):
        a=pi*i/4
        def pos(r,t):
            return (r*cos(a+t),r*sin(a+t))
        def pad(m,r,w,low,high):
            prism('Shield',m,2,s*low,s*high,[pos(r-13,-w),pos(r,-w),pos(r,w),pos(r-13,w)],2)
        pad('ceramic' if i%2 else 'amber',83,.29,30,61)
        pad('ink',86,.20,37,54)
        pad('glow',88,.13,41,51)
        if i%2:
            pad('steel',79,.095,0,30)
joint='Slide'
bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=3,radius=1)
obj=bpy.context.object
for coll in list(obj.users_collection):
    coll.objects.unlink(obj)
groups[joint].objects.link(obj)
obj.data.materials.append(paint['glow'])
