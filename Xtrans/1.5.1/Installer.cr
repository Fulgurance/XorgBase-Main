class Target < ISM::Software
    
    def configure
        super

        runLocalTool(name: "Configure",
                     arguments: "--prefix=/usr          \
                                 --sysconfdir=/etc       \
                                 --localstatedir=/var    \
                                 --disable-static        \
                                 --docdir=/usr/share/doc/#{versionName}",
                     path: inSourceBuildPath)
    end
    
    def build
        super

        runMakeCommand(path: inSourceBuildPath)
    end
    
    def prepareInstallation
        super

        runMakeCommand( arguments:  "DESTDIR=#{stagedPath} install",
                    path:       inSourceBuildPath)

        createDirectory(path: "#{stagedPath}etc/sysconfig")

        createFilesData = <<-CODE
        /tmp/.ICE-unix dir 1777 root root
        /tmp/.X11-unix dir 1777 root root
        CODE
        writeFile(path: "#{stagedPath}etc/sysconfig/createfiles", data: createFilesData)
    end

end
