# NS-3 Docker Image
https://www.nsnam.org/releases/ns-3-48/

Docker recipe for building and starting an ns-3.48 image

## Building the image
You can build the docker image by running:
```
make build
```

(Typically only needed once)

## Starting the image

To start the image, run:
```
make start
```

Run an example:
```
cd /home/ns3/ns-3.48
./ns3 run first
```

Run an own project (must be in scratch folder):
```
cd /home/ns3/ns-3.48
./ns3 run my-simulation
```

## Output/input files

Any files in the folders *scratch* and *results* will be available in the Docker Container.

