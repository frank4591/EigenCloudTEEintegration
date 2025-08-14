# Deployment Guide

## Creating a template

**Note that the following image created is not reproducible and has little security guarantees.**

**Use the existing `compute-tdx-template` instance if you can and skip to [making edits](#making-edits).**

Put `compute-tee.service` into `/etc/systemd/system/compute-tee.service`

Then run

```sh
sudo systemctl enable compute-tee
sudo systemctl start compute-tee
```

## Making edits

On dev server (expected `g@g-tdx`)
```
cargo build --release
```

On template instance
```sh
sudo systemctl stop compute-tee
```

Locally
```sh
gcloud compute scp \                 
--zone=us-east1-c \
g@g-tdx:/home/g/compute-tee/target/release/compute-tee \
tmp-compute-tee
    
gcloud compute scp \                 
--zone=us-east1-c \
tmp-compute-tee \                      
root@compute-tdx-template:/usr/local/bin/compute-tee

rm tmp-compute-tee
```

On template instance
```sh
sudo systemctl start compute-tee
```

## Creating the image

Follow `https://cloud.google.com/compute/docs/images/create-custom`.

## Provisioning a Compute TEE from a template

```sh
gcloud compute instances create compute-tdx-fun-time \
  --confidential-compute-type=TDX \
  --machine-type=c3-standard-4 \
  --maintenance-policy=TERMINATE \
  --image-project=$(gcloud config get-value project) \
  --image=compute-tdx-template-v1 \
  --zone=us-east1-c \
  --boot-disk-size=128GB \
  --metadata=ssh-keys="compute:$(cat ~/.ssh/shared.pub)"
```

This tag opens up the *eigen port*: 31634.
```sh
gcloud compute instances add-tags compute-tdx-fun-time \
  --tags=compute-tee \
  --zone=us-east1-c
```

## Test an existing TEE

Locally, call the following with `<PATH_TO_COMPOSE>` and `<COMPUTE_TEE_IP>` filled in:
```sh
export COMPUTE_TEE_URL=http://<COMPUTE_TEE_IP>:31634
```

Encrypt the `.env.private` you wish to send
```sh
age -r <AGE_RECIPIENT> -o <ENCRYPTED_OUTPUT_FILE> <INPUT_FILE>
```

```sh
jq -n \
  --rawfile compose_yml <PATH_TO_COMPOSE>  \
  --rawfile public_env <PATH_TO_PUBLIC_ENV> \
  --rawfile mnemonic <PATH_TO_ENCRYPTED_ENV>  \
  --rawfile age_encryption_identity <PATH_TO_MNEMONIC> \
  --arg encrypted_env "$(base64 -w 0 <PATH_TO_AGE_ENCRYPTION_IDENTITY>)" \
  '{
    "compose_files": {
      "compose_yml": $compose_yml, 
      "public_env": $public_env, 
      "encrypted_env": $encrypted_env
    }, 
    "key_material": {
      "mnemonic": $mnemonic, 
      "age_encryption_identity": $age_encryption_identity
    }
  }' | curl -X POST $COMPUTE_TEE_URL/start -H "Content-Type: application/json" -d @-
```

```sh
curl $COMPUTE_TEE_URL/logs
``` 

### For existing local files
```sh
age -r $(cat ./testdata/recipient.txt) -o ./testdata/.encrypted.env ./testdata/.private.env
```

```sh
jq -n \
  --rawfile compose_yml ./testdata/docker-compose.yml \
  --rawfile public_env ./testdata/.public.env \
  --rawfile mnemonic ./testdata/mnemonic \
  --rawfile age_encryption_identity ./testdata/identity.txt \
  --arg encrypted_env "$(base64 -w 0 ./testdata/.encrypted.env)" \
  '{
    "compose_files": {
      "compose_yml": $compose_yml, 
      "public_env": $public_env, 
      "encrypted_env": $encrypted_env
    }, 
    "key_material": {
      "mnemonic": $mnemonic, 
      "age_encryption_identity": $age_encryption_identity
    }
  }' | curl -X POST $COMPUTE_TEE_URL/start -H "Content-Type: application/json" -d @-
```

