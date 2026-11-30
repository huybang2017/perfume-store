import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import {
  IsInt,
  IsNumber,
  IsOptional,
  IsString,
  Max,
  MaxLength,
  Min,
} from 'class-validator';

export class CreateReceiptDto {
  @ApiProperty()
  @IsString()
  variantId: string;

  @ApiProperty()
  @IsString()
  supplierId: string;

  @ApiProperty()
  @IsInt()
  @Min(1)
  @Max(100_000)
  quantity: number;

  @ApiProperty({ description: 'Giá mua một đơn vị (VNĐ)' })
  @IsNumber()
  @Min(0)
  @Max(1_000_000_000)
  purchasePrice: number;

  @ApiPropertyOptional()
  @IsOptional()
  @IsString()
  @MaxLength(500)
  note?: string;
}
